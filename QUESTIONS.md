# Initial Questions — F1 Live Timing Board

Please answer these so I can build exactly what you need.

## Track Map & Visualization

1. **How detailed should the track map be?** Options:
   - Simplified outline (easier to build, works for all circuits)
   - Detailed SVG with corners, DRS zones, pit lane
   - Satellite/realistic style

2. **What size should the map be on screen?** Full-page focus, or side-by-side with the timing tower?

3. **How should cars be represented on the map?** (colored dots with driver number, team-colored icons, miniature car shapes)

4. **Do you want the map to show the racing line or just the track outline?**

## Timing Data

5. **What information is most important to you in the timing tower?** Rank these or pick your top priorities:
   - Position
   - Driver name/number
   - Gap to leader
   - Interval to car ahead
   - Last lap time
   - Best lap time
   - Sector times (S1, S2, S3)
   - Tire compound and age
   - Pit stop count
   - Speed trap

6. **Do you want color coding for sector/lap times?** (green = personal best, purple = session best, yellow = slower, like the official F1 app)

7. **Should it show all session types?** (FP1, FP2, FP3, Qualifying, Sprint, Race) or focus on specific ones?

## Real-time Behavior

8. **How should the app behave when there's no live session?** Options:
   - Show the most recent session's final results
   - Show the next upcoming session countdown
   - Replay a past session
   - Blank/placeholder state

9. **Do you want any historical data features?** (e.g., look up past race results, compare driver performances across races)

## Notifications & Extras

10. **Do you want any alerts/highlights?** (e.g., fastest lap notification, position change animation, incident alerts)

11. **Do you want team radio transcripts if available from the API?**

12. **Do you care about weather data?** (track temp, air temp, rain probability — available from OpenF1)

## Session Schedule

13. **Should the app automatically detect when a session is live, or do you want to manually trigger "go live"?**

14. **Do you want a race calendar/schedule view?** (upcoming races, session times in your timezone)

## Usage

15. **Will you use this on a desktop browser, mobile, or both?** This affects the layout design significantly.

16. **Would you want to run this on a second monitor during race weekends?** (affects whether we optimize for a "set it and forget it" full-screen view)
