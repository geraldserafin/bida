import { assert, describe, it } from "@effect/vitest";
import {
  addDays,
  daysBetween,
  daysInMonth,
  isTimeZone,
  localDay,
  makeDay,
  maxDay,
  minDay,
  parts,
  shiftMonth,
} from "./dates.ts";

describe("days", () => {
  it("adding days goes across months and years", () => {
    assert.strictEqual(addDays("2027-01-30", 3), "2027-02-02");
    assert.strictEqual(addDays("2026-12-31", 1), "2027-01-01");
    assert.strictEqual(addDays("2027-03-01", -1), "2027-02-28");
  });

  it("adding days is not fooled by a change of the clocks", () => {
    assert.strictEqual(addDays("2027-03-27", 1), "2027-03-28");
    assert.strictEqual(addDays("2027-10-30", 2), "2027-11-01");
  });

  it("counts the days between two days, backwards too", () => {
    assert.strictEqual(daysBetween("2027-01-01", "2027-01-31"), 30);
    assert.strictEqual(daysBetween("2027-01-31", "2027-01-01"), -30);
    assert.strictEqual(daysBetween("2027-02-10", "2027-02-10"), 0);
    assert.strictEqual(daysBetween("2026-12-25", "2027-01-05"), 11);
  });

  it("knows how long each month is, leap years included", () => {
    assert.strictEqual(daysInMonth(2027, 1), 31);
    assert.strictEqual(daysInMonth(2027, 2), 28);
    assert.strictEqual(daysInMonth(2028, 2), 29);
    assert.strictEqual(daysInMonth(2027, 4), 30);
  });

  it("splits a day into its parts and puts it back together", () => {
    assert.deepStrictEqual(parts("2027-03-05"), {
      year: 2027,
      month: 3,
      date: 5,
    });
    assert.strictEqual(makeDay(2027, 3, 5), "2027-03-05");
    assert.strictEqual(makeDay(2027, 12, 31), "2027-12-31");
  });

  it("shifts a month across the turn of the year", () => {
    assert.deepStrictEqual(shiftMonth(2027, 1, -1), { year: 2026, month: 12 });
    assert.deepStrictEqual(shiftMonth(2026, 12, 1), { year: 2027, month: 1 });
    assert.deepStrictEqual(shiftMonth(2027, 5, 14), { year: 2028, month: 7 });
    assert.deepStrictEqual(shiftMonth(2027, 5, 0), { year: 2027, month: 5 });
  });

  it("picks the earlier and the later of two days", () => {
    assert.strictEqual(minDay("2027-01-05", "2026-12-31"), "2026-12-31");
    assert.strictEqual(maxDay("2027-01-05", "2026-12-31"), "2027-01-05");
    assert.strictEqual(minDay("2027-01-05", "2027-01-05"), "2027-01-05");
  });
});

describe("time zones", () => {
  it("the same moment can be a different day in another time zone", () => {
    const lateEvening = new Date("2027-01-05T23:30:00Z");
    assert.strictEqual(localDay(lateEvening, "UTC"), "2027-01-05");
    assert.strictEqual(localDay(lateEvening, "Europe/Warsaw"), "2027-01-06");
    assert.strictEqual(localDay(lateEvening, "America/New_York"), "2027-01-05");
  });

  it("tells a real time zone from a made-up one", () => {
    assert.isTrue(isTimeZone("Europe/Warsaw"));
    assert.isTrue(isTimeZone("UTC"));
    assert.isFalse(isTimeZone("Europe/Gdansk"));
    assert.isFalse(isTimeZone("not a zone"));
  });
});
