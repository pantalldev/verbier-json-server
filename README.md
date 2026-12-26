# Verbier on json-server 0.9.0

[json-server](https://github.com/typicode/json-server) 0.9.0 (November 2016) broke three things that worked in 0.8.23. This tests whether [Verbier](https://github.com/pantalldev/verbier) would have stopped that release, using only the example requests in the older version's README.

**Result: it would have blocked the release, but it caught one of the three bugs.**

| Bug in 0.9.0 | Caught | Why |
|---|---|---|
| Editing an item changes its ID from `1` to `"1"` ([#396](https://github.com/typicode/json-server/issues/396)) | Yes | After the README's `PUT /posts/1`, the post's comments disappear from `GET /posts/1?_embed=comments`. |
| Filtering for `false` returns nothing ([#412](https://github.com/typicode/json-server/issues/412)) | No | No README example filters on true or false. |
| The second new item sent as a form crashes ([#411](https://github.com/typicode/json-server/issues/411)) | No | The README says to send JSON, so no example sends a form. |

Of 31 requests, 20 matched and 11 differed, reported as 9 differences. Two of them blocked the release, and both are the comments disappearing. Comparing 0.8.23 with itself gave no differences.

Reading json-server's own code might not have shown the ID bug. Installing 0.9.0 today doesn't reproduce it; it returns when the packages it depends on are limited to those available on its release date.

## What this doesn't show

- **It isn't a catch rate.** It's one release of one app, chosen because its bugs were already known.
- **The requests decide what gets caught.** Two bugs were missed because nothing exercised them. Recorded real traffic might have done, but there is none for 2016.
- **The report was noisy.** One cause was listed several times. One of the 9 is not one of the three bugs: new comments now store `postId` as text, and 0.9.0's changelog says it stopped converting strings on purpose.
- **The bug was hard to read in this run.** Verbier printed the ID change as `1 → 1`, because it didn't show the difference between a number and text. That was fixed afterwards. The saved results are from the original run.

## How it was set up

1. `requests.json` is every example route in the [0.8.23 README](https://github.com/typicode/json-server/blob/v0.8.23/README.md#routes), 31 in all, against that README's example data. The only change in order is that `DELETE` runs last, so the other examples have data. The README gives no body for writes, so they all send its one example body, `{"name": "Foobar"}`.
2. The bugs were known before the requests were chosen, which is why the requests come from the README and weren't written for this test. They were [committed before the first run](https://github.com/pantalldev/verbier-json-server/commits/main).
3. `versions/` pins each release to the packages available when it came out.
4. `confirm.sh` triggers each bug directly, to show that 0.9.0 has all three and 0.8.23 has none. It is separate from Verbier's test.

[The first run](https://github.com/pantalldev/verbier-json-server/actions/runs/52015625740) has the full log, and `results/` has the saved output. To repeat it, run the Test workflow.
