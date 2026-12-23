// Run after a stock Godot Web export. Only the preloader sees this cache;
// never intercept wallet requests, Telegram, ads or the rest of the page.
import { createHash } from "node:crypto";
import { readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

// This function is embedded in the browser loader, without Node dependencies.
async function fetchGameFile(file, size, versions) {
  const version = versions[file];
  if (!version) return fetch(file);
  const url = new URL(file, document.baseURI);
  url.searchParams.set("v", version);
  const name = "balance-tower-v1:" + url.pathname;
  let cache;
  let timeout;
  try {
    // Storage may be blocked or slow in embedded browsers.
    const lookup = async () => {
      cache = await caches.open(name);
      const hit = await cache.match(url.href);
      if (!hit) return;
      const bytes = await hit.arrayBuffer();
      if (bytes.byteLength === size) {
        const hash = new Uint8Array(await crypto.subtle.digest("SHA-256", bytes));
        const hex = Array.from(hash, n => n.toString(16).padStart(2, "0")).join("");
        if (hex === version) return new Response(bytes, {
          headers: { "Content-Type": file.endsWith(".wasm") ? "application/wasm" : "application/octet-stream" }
        });
      }
      await cache.delete(url.href);
    };
    const cached = await Promise.race([
      lookup(),
      new Promise(resolve => { timeout = setTimeout(resolve, 1500); })
    ]);
    if (cached) return cached;
  } catch {
    // A denied or evicted cache must never prevent a normal launch.
  } finally {
    clearTimeout(timeout);
  }

  const response = await fetch(url.href);
  if (response.status === 206) throw new Error("Partial game download: " + file);
  if (cache && response.status === 200) {
    // Stream the original to Godot immediately. Only discard an older version
    // after a successful write, and never touch another file's cache.
    const store = async copy => {
      const previous = await cache.keys();
      await cache.put(url.href, copy);
      for (const entry of previous) {
        if (entry.url !== url.href) await cache.delete(entry);
      }
    };
    store(response.clone()).catch(() => {});
  }
  return response;
}

function replaceOnce(source, needle, replacement) {
  if (source.split(needle).length !== 2) {
    throw new Error("Expected one " + needle + " in a fresh Godot 4.6 web export");
  }
  return source.replace(needle, () => replacement);
}

const dir = process.argv[2] || "build/web";
const sha = bytes => createHash("sha256").update(bytes).digest("hex");
const versions = {};
for (const file of ["index.wasm", "index.pck"]) {
  versions[file] = sha(readFileSync(join(dir, file)));
}
const js = join(dir, "index.js");
const html = join(dir, "index.html");
const loader = replaceOnce(readFileSync(js, "utf8"), "return fetch(file).then(function (response) {",
  fetchGameFile.toString() + "\n\t\treturn fetchGameFile(file, fileSize, " +
  JSON.stringify(versions) + ").then(function (response) {");
const page = replaceOnce(readFileSync(html, "utf8"), 'src="index.js"', 'src="index.js?v=' + sha(loader) + '"');
writeFileSync(js, loader);
writeFileSync(html, page);
