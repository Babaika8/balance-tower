CREATE TABLE IF NOT EXISTS wallets (
  user_id INTEGER PRIMARY KEY,
  balance INTEGER NOT NULL DEFAULT 0 CHECK (balance BETWEEN 0 AND 9007199254740991),
  legacy_count INTEGER NOT NULL DEFAULT 0 CHECK (legacy_count BETWEEN 0 AND 2)
);

-- A zero delta is a permanent rejection, not a pending request.
CREATE TABLE IF NOT EXISTS wallet_events (
  user_id INTEGER NOT NULL REFERENCES wallets(user_id),
  id TEXT NOT NULL,
  kind TEXT NOT NULL,
  delta INTEGER NOT NULL,
  purchase TEXT,
  PRIMARY KEY (user_id, id)
) WITHOUT ROWID;

CREATE UNIQUE INDEX IF NOT EXISTS wallet_refunded
  ON wallet_events(user_id, purchase) WHERE purchase IS NOT NULL AND delta > 0;

-- Compute each decision at insertion time, not from a snapshot of the
-- balance taken before the batch. Replays never enter the trigger body.
CREATE VIEW IF NOT EXISTS wallet_input AS
  SELECT user_id, id, kind, delta, purchase FROM wallet_events;

CREATE TRIGGER IF NOT EXISTS wallet_apply
INSTEAD OF INSERT ON wallet_input
WHEN NOT EXISTS (
  SELECT 1 FROM wallet_events WHERE user_id = NEW.user_id AND id = NEW.id
)
BEGIN
  INSERT INTO wallet_events (user_id, id, kind, delta, purchase)
  SELECT NEW.user_id, NEW.id, NEW.kind,
    CASE
      WHEN NEW.kind = 'legacy' AND legacy_count >= 2 THEN 0
      WHEN NEW.kind = 'refund' THEN COALESCE((
        SELECT -paid.delta FROM wallet_events paid
        WHERE paid.user_id = NEW.user_id AND paid.id = NEW.purchase
          AND paid.kind IN ('magnet', 'slow', 'stabil') AND paid.delta < 0
          AND NOT EXISTS (
            SELECT 1 FROM wallet_events
            WHERE user_id = NEW.user_id AND purchase = NEW.purchase AND delta > 0
          )
      ), 0)
      WHEN balance + NEW.delta < 0 THEN 0
      ELSE NEW.delta
    END, NEW.purchase
  FROM wallets WHERE user_id = NEW.user_id;

  UPDATE wallets
  SET balance = balance + e.delta,
      legacy_count = legacy_count + (e.kind = 'legacy')
  FROM wallet_events e
  WHERE wallets.user_id = NEW.user_id
    AND e.user_id = NEW.user_id AND e.id = NEW.id AND e.delta <> 0;
END;
