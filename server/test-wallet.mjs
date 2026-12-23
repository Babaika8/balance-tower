// Run with Node 26: node server/test-wallet.mjs
import assert from "node:assert/strict";
import { createHmac, randomBytes } from "node:crypto";
import { readFileSync } from "node:fs";
import { registerHooks } from "node:module";
import { DatabaseSync } from "node:sqlite";
import test from "node:test";

// Wrangler loads index.js as ESM despite the package's CommonJS setting.
const entry = new URL("./src/index.js", import.meta.url).href;
const hook = registerHooks({
  load(url, context, next) {
    return next(url, url === entry ? { ...context, format: "module" } : context);
  },
});
const { default: worker } = await import(entry);
hook.deregister();

const schema = readFileSync(new URL("./wallet.sql", import.meta.url), "utf8");
const id = n => n.toString(16).padStart(32, "0");
const event = (n, kind, fields) => ({ id: id(n), kind, ...fields });
const legacy = (n, amount) => event(n, "legacy", { amount });
const refund = (n, purchase) => event(n, "refund", { purchase: id(purchase) });
const expected = (balance, ...decisions) => ({
  balance,
  results: decisions.map(n => ({ id: id(Math.abs(n)), accepted: n > 0 })),
});

function signedData(token, userId, age = 0) {
  const params = new URLSearchParams({
    auth_date: String(Math.floor(Date.now() / 1000) - age),
    query_id: randomBytes(8).toString("hex"),
    user: JSON.stringify({ id: userId }),
  });
  const secret = createHmac("sha256", "WebAppData").update(token).digest();
  const data = [...params].map(([key, value]) => key + "=" + value).join("\n");
  params.set("hash", createHmac("sha256", secret).update(data).digest("hex"));
  return params.toString();
}

function setup(t, { failFinalReadOnce = false } = {}) {
  const sql = new DatabaseSync(":memory:");
  t.after(() => sql.close());
  sql.exec(schema);
  sql.exec(schema); // Reapplying the migration must be safe.
  const token = randomBytes(32).toString("hex");
  const calls = [];
  // Model D1's serialized, all-or-nothing batch on a single SQLite connection.
  const DB = {
    prepare(query) {
      const stmt = sql.prepare(query);
      return {
        bind(...args) {
          return {
            first() {
              calls.push("read");
              return stmt.get(...args);
            },
            execute: () => ({ results: stmt.all(...args) }),
          };
        },
      };
    },
    async batch(statements) {
      calls.push("batch");
      sql.exec("BEGIN IMMEDIATE");
      try {
        const results = statements.map((stmt, i) => {
          if (failFinalReadOnce && i === statements.length - 1) {
            failFinalReadOnce = false;
            throw new Error("Simulated D1 read failure");
          }
          return stmt.execute();
        });
        sql.exec("COMMIT");
        return results;
      } catch (error) {
        sql.exec("ROLLBACK");
        throw error;
      }
    },
  };
  async function post(events, userId = 101, status = 200, initData = signedData(token, userId)) {
    const request = new Request("https://wallet.invalid/api/wallet", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ initData, events }),
    });
    const response = await worker.fetch(request, { DB, BOT_TOKEN: token });
    const body = await response.json();
    assert.equal(response.status, status, JSON.stringify(body));
    return body;
  }
  return { post, calls, sql, token };
}

test("phone and Mac: two imports, stable results, shared balance above int32", async t => {
  const { post, calls, sql } = setup(t);
  assert.deepEqual(await post([]), expected(0));
  assert.equal(sql.prepare("SELECT count(*) AS n FROM wallets").get().n, 0);
  const max = 2147483647;
  assert.deepEqual(await post([legacy(1, max)]), expected(max, 1));
  assert.deepEqual(await post([legacy(1, 7), legacy(2, max), legacy(3, 10)]),
    expected(2 * max, 1, 2, -3));
  assert.deepEqual(await post([legacy(3, 99), legacy(2, 1)]), expected(2 * max, -3, 2));
  assert.deepEqual(await post([]), expected(2 * max));
  assert.deepEqual(calls, ["read", "batch", "batch", "batch", "read"]);
});

test("server rewards, order, duplicate IDs and untrusted fields", async t => {
  const { post } = setup(t);
  const events = [
    event(4, "placement", { height: 1, delta: 800 }),
    event(3, "placement", { height: 10 }),
    event(2, "perfect", { amount: 900, purchase: id(1), delta: 300 }),
    event(1, "placement", { height: 100000 }),
    legacy(4, 500),
  ];
  const result = expected(100018, 4, 3, 2, 1, 4);
  assert.deepEqual(await post(events), result);
  assert.deepEqual(await post(events), result);
});

test("declined purchases stay declined after funding; exact boost prices", async t => {
  const { post } = setup(t);
  const events = [
    event(1, "magnet"), legacy(2, 105), event(1, "magnet"),
    event(3, "magnet", { delta: 100 }), event(4, "slow"), event(5, "stabil"),
    event(6, "slow"),
  ];
  assert.deepEqual(await post(events), expected(0, -1, 2, -1, 3, 4, 5, -6));
  assert.deepEqual(await post([legacy(7, 100), event(6, "slow"), event(1, "magnet")]),
    expected(100, 7, -6, -1));
});

test("refund only once, only for an earlier successful purchase", async t => {
  const { post } = setup(t);
  const events = [
    refund(1, 4), legacy(2, 40), refund(3, 2), event(4, "stabil"),
    event(5, "slow"), refund(6, 5), refund(1, 4),
    { ...refund(7, 4), delta: 999 }, refund(8, 4), refund(9, 7),
  ];
  const result = expected(40, -1, 2, -3, 4, -5, -6, -1, 7, -8, -9);
  assert.deepEqual(await post(events), result);
  assert.deepEqual(await post(events), result);
  assert.deepEqual(await post([event(10, "slow"), refund(11, 10)]), expected(40, 10, 11));
});

test("Telegram accounts have independent IDs, purchases and refunds", async t => {
  const { post } = setup(t);
  const other = 4500000123456;
  assert.deepEqual(await post([legacy(1, 30), event(2, "magnet")]), expected(0, 1, 2));
  assert.deepEqual(await post([refund(3, 2), legacy(1, 45)], other), expected(45, -3, 1));
  assert.deepEqual(await post([refund(3, 2)]), expected(30, 3));
  assert.deepEqual(await post([event(2, "slow"), refund(4, 2)], other), expected(45, 2, 4));
  assert.deepEqual(await post([]), expected(30));
});

test("competing purchases, retries and refunds cannot double spend", async t => {
  const { post } = setup(t);
  await Promise.all([post([legacy(1, 30)]), post([legacy(1, 30)])]);
  const buys = await Promise.all([2, 3, 2, 3].map(n => post([event(n, "magnet")])));
  assert.deepEqual(buys[0], buys[2]);
  assert.deepEqual(buys[1], buys[3]);
  assert.equal(buys.filter(b => b.results[0].accepted).length, 2);
  assert.ok(buys.every(b => b.balance === 0));
  const paid = buys[0].results[0].accepted ? 2 : 3;
  const refunds = await Promise.all([4, 5].map(n => post([refund(n, paid)])));
  assert.equal(refunds.filter(r => r.results[0].accepted).length, 1);
  assert.deepEqual(await post([]), expected(30));
});

test("invalid inputs and signatures never touch D1", async t => {
  const { post, calls, token } = setup(t);
  const valid = event(1, "perfect");
  for (const events of [undefined, null, {}, Array(33).fill(valid)]) await post(events, 101, 400);
  for (const invalid of [
    null, { kind: "perfect" }, { id: "A".repeat(32), kind: "perfect" },
    { id: "f".repeat(31), kind: "perfect" }, event(1, "delta", { delta: 100 }),
    ...[0, -1, 1.5, "5", 2147483648].map(n => legacy(2, n)),
    ...[0, 1.5, "1", 100001].map(height => event(2, "placement", { height })),
    event(2, "refund", { purchase: "z".repeat(32) }),
  ]) await post([valid, invalid], 101, 400);
  await post([valid], 101, 401, signedData("wrong", 101));
  await post([], 101, 401, signedData(token, 101, 86401));
  assert.deepEqual(calls, []);
});

test("32 events execute in numeric array order in one batch", async t => {
  const { post, calls } = setup(t);
  const full = Array.from({ length: 32 }, (_, i) => event(i + 1, "magnet"));
  full[9] = legacy(10, 30);
  const decisions = full.map((_, i) => i === 9 || i === 10 ? i + 1 : -(i + 1));
  assert.deepEqual(await post(full), expected(0, ...decisions));
  assert.deepEqual(calls, ["batch"]);
});

test("failure at the end of the batch rolls back both balance and decisions", async t => {
  const { post, sql } = setup(t, { failFinalReadOnce: true });
  await post([legacy(1, 50), event(2, "perfect")], 101, 500);
  assert.equal(sql.prepare("SELECT count(*) AS n FROM wallets").get().n, 0);
  assert.equal(sql.prepare("SELECT count(*) AS n FROM wallet_events").get().n, 0);
  assert.deepEqual(await post([]), expected(0));
  assert.deepEqual(await post([legacy(1, 30)]), expected(30, 1));
});
