const isId = value => typeof value === "string" && /^[0-9a-f]{32}$/.test(value);

// Only these server-derived fields reach SQL. Refund prices come from the ledger.
export function normalizeEvents(events) {
  if (!Array.isArray(events) || events.length > 32) return null;
  const normalized = [];
  for (const event of events) {
    if (!isId(event?.id)) return null;
    const { id, kind, amount, height, purchase } = event;
    let delta;
    switch (kind) {
      case "legacy":
        if (!Number.isInteger(amount) || amount < 1 || amount > 2147483647) return null;
        delta = amount;
        break;
      case "placement":
        if (!Number.isInteger(height) || height < 1 || height > 100000) return null;
        delta = 1 + (height % 10 === 0 ? height : 0);
        break;
      case "perfect": delta = 5; break;
      case "magnet": delta = -30; break;
      case "slow": delta = -35; break;
      case "stabil": delta = -40; break;
      case "refund":
        if (!isId(purchase)) return null;
        delta = 0;
        break;
      default: return null;
    }
    normalized.push({ id, kind, delta, purchase: kind === "refund" ? purchase : null });
  }
  return normalized;
}

export async function applyWalletEvents(db, userId, events) {
  if (!events.length) {
    const row = await db.prepare("SELECT balance FROM wallets WHERE user_id = ?")
      .bind(userId).first();
    return { balance: row?.balance ?? 0, results: [] };
  }

  // A single D1 transaction. The view's trigger sees the preceding event's
  // balance, even for multiple purchases or a purchase and refund in one batch.
  const ids = events.map(event => event.id);
  const [, , { results: rows }] = await db.batch([
    db.prepare("INSERT INTO wallets (user_id) VALUES (?) ON CONFLICT DO NOTHING")
      .bind(userId),
    db.prepare(`
      INSERT INTO wallet_input (user_id, id, kind, delta, purchase)
      SELECT ?, value ->> '$.id', value ->> '$.kind', value ->> '$.delta', value ->> '$.purchase'
      FROM json_each(?) ORDER BY key
    `).bind(userId, JSON.stringify(events)),
    db.prepare(`
      SELECT w.balance, e.id, e.delta
      FROM wallets w JOIN wallet_events e ON e.user_id = w.user_id
      WHERE w.user_id = ? AND e.id IN (SELECT value FROM json_each(?))
    `).bind(userId, JSON.stringify(ids)),
  ]);
  const decisions = new Map(rows.map(row => [row.id, row.delta !== 0]));
  return {
    balance: rows[0].balance,
    results: ids.map(id => ({ id, accepted: decisions.get(id) })),
  };
}
