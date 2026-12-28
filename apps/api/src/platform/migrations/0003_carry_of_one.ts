import { Effect } from "effect";
import { SqlClient } from "effect/sql";

export default Effect.gen(function* () {
  const sql = yield* SqlClient.SqlClient;
  yield* sql`ALTER TABLE period_moves DROP CONSTRAINT period_moves_check`;
  yield* sql`
    UPDATE period_moves m SET user_id = one.user_id
    FROM periods p, (
      SELECT household_id, min(user_id::text)::uuid AS user_id
      FROM household_members GROUP BY household_id HAVING count(*) = 1
    ) one
    WHERE m.kind = 'carry' AND m.user_id IS NULL
      AND p.id = m.period_id AND p.closed_at IS NULL
      AND one.household_id = m.household_id
  `;
});
