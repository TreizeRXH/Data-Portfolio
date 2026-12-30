# DE-103: What is wrong with the readings data?

**From:** Tom Beckett, Senior Data Engineer
**To:** Rudy
**Due:** end of week 1

Before we build anything on `raw.readings`, I want to know what's in it. Please profile the table and write up what you find. Don't fix anything yet.

For each problem, give me the number of rows, one example, and what you think we should do: fix it, reject it, or ask the device team.

Look for at least these:
- messages that arrived more than once
- missing or impossible temperatures
- device IDs we don't recognise
- timestamps that can't be right

There is one more problem that no single row will show you. It only appears when you compare groups of devices. Find it, and tell me what you think caused it.

Keep it to one page.

Tom
