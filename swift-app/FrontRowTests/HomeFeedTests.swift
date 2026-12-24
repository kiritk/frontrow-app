import Foundation
import Testing
import UIKit
@testable import FrontRow

struct HomeFeedTests {
    private let today = EventDay(year: 2026, month: 12, day: 24)

    private func event(_ id: String, _ day: String, _ type: EventType = .concert) -> Event {
        Event(id: id, title: id, type: type, venue: "Venue", day: EventDay(day)!)
    }

    private func sections(_ events: [Event], _ filter: HomeFilter = .none) -> [HomeFeed.Section] {
        guard case .sections(let sections) = HomeFeed(events: events, filter: filter, today: today).content
        else { return [] }
        return sections
    }

    @Test func homeShowsOnlyTheSoonestUpcomingEvent() {
        let result = sections([
            event("later", "2027-02-01"), event("today", "2026-12-24"), event("soon", "2026-12-30"),
        ])
        #expect(result.map(\.title) == ["Upcoming (3)"])
        #expect(result[0].events.map(\.id) == ["today"])
        #expect(result[0].showsViewAll)
    }

    @Test func pastEventsAreGroupedByYearNewestFirst() {
        let result = sections([
            event("a", "2024-05-01"), event("b", "2026-01-02"), event("c", "2026-06-12"),
            event("d", "2025-03-03"), event("e", "2025-04-04"),
        ])
        #expect(result.map(\.title) == ["Recent", "2025", "2024"])
        #expect(result.map(\.detail) == [nil, "2 events", "1 event"])
        #expect(result[0].events.map(\.id) == ["c", "b"])
    }

    @Test func upcomingFilterListsEveryUpcomingEvent() {
        let result = sections(
            [event("b", "2027-02-01"), event("a", "2026-12-30"), event("old", "2026-01-01")],
            HomeFilter(upcomingOnly: true)
        )
        #expect(result.count == 1)
        #expect(result[0].events.map(\.id) == ["a", "b"])
        #expect(!result[0].showsViewAll)
    }

    @Test func typeAndYearFiltersCombine() {
        let result = sections(
            [event("a", "2025-01-01"), event("b", "2025-01-02", .comedy), event("c", "2024-01-01", .comedy)],
            HomeFilter(type: .comedy, year: 2025)
        )
        #expect(result.flatMap(\.events).map(\.id) == ["b"])
    }

    @Test func placeholderShowsOnlyWithoutFilters() {
        let past = [event("a", "2025-01-01")]
        #expect(HomeFeed(events: past, filter: .none, today: today).showsUpcomingPlaceholder)
        #expect(HomeFeed(events: [], filter: .none, today: today).showsUpcomingPlaceholder)
        #expect(!HomeFeed(events: past, filter: HomeFilter(year: 2025), today: today).showsUpcomingPlaceholder)
        #expect(HomeFeed(events: past, filter: HomeFilter(upcomingOnly: true), today: today).content == .noMatches)
    }
}

struct EventTests {
    @Test func countdownText() {
        let today = EventDay(year: 2026, month: 12, day: 30)
        #expect(EventDay("2026-12-30")!.countdown(from: today) == "Today")
        #expect(EventDay("2026-12-31")!.countdown(from: today) == "Tomorrow")
        #expect(EventDay("2027-01-03")!.countdown(from: today) == "In 4 days")
    }

    @Test func daysAreCountedAcrossClockChanges() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles")!
        let before = EventDay(year: 2026, month: 3, day: 7)
        #expect(EventDay(year: 2026, month: 3, day: 9).days(since: before, calendar: calendar) == 2)
        #expect(before.adding(days: 2, calendar: calendar) == EventDay(year: 2026, month: 3, day: 9))
    }

    @Test func invalidDatesAreRejected() {
        #expect(EventDay("2026-13-01") == nil)
        #expect(EventDay("soon") == nil)
        #expect(EventDay("2026-06-12T00:00:00Z") == EventDay(year: 2026, month: 6, day: 12))
    }

    @Test func longDateMatchesTheDesign() {
        #expect(EventDay(year: 2026, month: 6, day: 12).longText == "June 12, 2026")
    }

    @Test func venueLineFallsBackToThePlace() {
        let event = Event(id: "1", title: "Bridge", type: .landmark,
                          venue: "San Francisco, California, United States",
                          location: "San Francisco, California, United States",
                          day: EventDay(year: 2025, month: 1, day: 1))
        #expect(event.venueLine == "San Francisco, California")
    }

    @Test func teamAbbreviationsAreUniqueInEachLeague() {
        #expect(TeamDirectory.all.count == 62)
        let codes = Set(TeamDirectory.all.map { $0.league + $0.abbreviation })
        #expect(codes.count == 62)
    }

    @Test(arguments: [
        "Outfit-Regular", "Outfit-Medium", "Outfit-SemiBold", "InstrumentSerif-Italic",
        "Audiowide-Regular", "Limelight-Regular", "Modak", "Iceland-Regular", "Zain-Regular",
    ])
    func fontIsBundled(name: String) {
        #expect(UIFont(name: name, size: 12) != nil)
    }
}
