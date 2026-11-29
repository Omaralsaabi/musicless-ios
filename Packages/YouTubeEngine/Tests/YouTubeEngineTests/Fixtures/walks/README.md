# Walk replay fixture

`device_walks.json` holds recorded `/player` walks for 22 cases: the clients asked, each answer's
status, reason, deliveries and flags, and what the walk did. `WalkReplayTests` replays the
signed-out walks through `SourceWalker`. Licence: MIT, LICENSE-YouTubeEngine.

It holds video ids and YouTube's refusal texts, no visitor ids, addresses or tokens.
