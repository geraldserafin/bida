import { assert, describe, it } from "@effect/vitest";
import {
  cycleOf,
  dayLabel,
  instantOn,
  money,
  nameOf,
  statusOf,
} from "./core.ts";
import { localDay } from "./dates.ts";
import type { HouseholdRow, PeriodRow } from "./store.ts";

const household = (cycle: Partial<HouseholdRow>): HouseholdRow => ({
  id: "h1",
  name: "Dom",
  timeZone: "Europe/Warsaw",
  cycleKind: "monthly",
  cycleDay: null,
  cycleWeeks: null,
  cycleAnchor: null,
  createdAt: new Date("2027-01-01T00:00:00Z"),
  ...cycle,
});

const period = (id: string, closedAt: Date | null = null): PeriodRow => ({
  id,
  householdId: "h1",
  startsOn: "2027-01-01",
  endsOn: "2027-01-31",
  closedAt,
  carryOutMinor: null,
});

describe("money in the change log", () => {
  it("writes grosze as złote with a comma", () => {
    assert.strictEqual(money(1234), "12,34 zł");
    assert.strictEqual(money(5), "0,05 zł");
    assert.strictEqual(money(0), "0,00 zł");
  });

  it("groups thousands with a space that does not break", () => {
    assert.strictEqual(money(123456789), "1\u00a0234\u00a0567,89 zł");
  });

  it("puts a real minus sign before amounts below zero", () => {
    assert.strictEqual(money(-4599), "−45,99 zł");
    assert.strictEqual(money(-1), "−0,01 zł");
  });
});

describe("names and days for people", () => {
  it("shows the name, or the e-mail without one", () => {
    assert.strictEqual(
      nameOf({ name: "Ania", email: "ania@example.com" }),
      "Ania",
    );
    assert.strictEqual(
      nameOf({ name: null, email: "ania@example.com" }),
      "ania@example.com",
    );
  });

  it("writes a day the Polish way", () => {
    assert.strictEqual(dayLabel("2027-01-05"), "5.01.2027");
    assert.strictEqual(dayLabel("2027-12-31"), "31.12.2027");
  });
});

describe("the cycle of a household", () => {
  it("monthly starts on the 1st unless another day is set", () => {
    assert.deepStrictEqual(cycleOf(household({})), { kind: "monthly", day: 1 });
    assert.deepStrictEqual(cycleOf(household({ cycleDay: 10 })), {
      kind: "monthly",
      day: 10,
    });
  });

  it("every few weeks, from a default Monday when none is set", () => {
    assert.deepStrictEqual(
      cycleOf(
        household({
          cycleKind: "weeks",
          cycleWeeks: 2,
          cycleAnchor: "2027-01-04",
        }),
      ),
      { kind: "weeks", weeks: 2, anchor: "2027-01-04" },
    );
    assert.deepStrictEqual(cycleOf(household({ cycleKind: "weeks" })), {
      kind: "weeks",
      weeks: 1,
      anchor: "2026-01-05",
    });
  });

  it("manual has nothing else to say", () => {
    assert.deepStrictEqual(
      cycleOf(household({ cycleKind: "manual", cycleDay: 10 })),
      {
        kind: "manual",
      },
    );
  });
});

describe("the status of a period", () => {
  const current = period("p2");

  it("a closed period is closed, whatever else it is", () => {
    assert.strictEqual(statusOf(period("p1", new Date()), current), "closed");
    assert.strictEqual(statusOf(period("p2", new Date()), current), "closed");
  });

  it("an open period is the current one or the next one", () => {
    assert.strictEqual(statusOf(period("p2"), current), "current");
    assert.strictEqual(statusOf(period("p3"), current), "next");
  });
});

describe("the moment of an expense on a day", () => {
  const later = new Date("2027-06-01T00:00:00Z");

  it("is noon-ish on that day, in the time zone of the household", () => {
    for (const zone of [
      "Europe/Warsaw",
      "America/New_York",
      "Pacific/Auckland",
    ]) {
      const instant = instantOn("2027-01-05", zone, later);
      assert.strictEqual(localDay(instant, zone), "2027-01-05", zone);
    }
  });

  it("is never in the future: today gives now", () => {
    const now = new Date("2027-01-05T08:00:00Z");
    assert.strictEqual(instantOn("2027-01-05", "Europe/Warsaw", now), now);
    assert.strictEqual(instantOn("2027-01-06", "Europe/Warsaw", now), now);
  });
});
