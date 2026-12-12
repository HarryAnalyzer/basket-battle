# Basket Battle

Build a basket of tokenized stocks live on Base, get your investor card, and challenge a friend.
Whoever's basket wins the race, wins.

Built for Base **Stocks Maxxing Season** (track: Programmable Stock Markets, also fits Meme and Community Economies).

## What it does

1. **Pick stocks and weights** from the US stocks that have a live onchain price feed on Base
   (Nvidia, Apple, Tesla, SpaceX, Anthropic, Microsoft, Alphabet, Meta, Amazon, Strategy, Circle, Intel, SanDisk).
2. **Get an investor card.** The mix reveals a personality (AI Maximalist, Frontier Hunter, Diamond Hands, ...).
   The card is a downloadable image, ready to post.
3. **Challenge a friend.** The whole basket lives in the link. A friend builds a counter-basket, and both are
   raced from the same starting line using real onchain price history.
4. **Save it onchain.** Connect a wallet and save the basket to `BasketBoard`, a contract on Base that has no
   owner and holds no funds. The **Leaderboard** tab then ranks every saved basket by return, with a time window,
   a search and pages of 50. A visitor whose wallet is connected to the site sees their own rank in the top bar.

## How it works

- **One file, no backend, no signup.** `index.html` is the whole app, and nothing needs a wallet except
  saving to the leaderboard.
- **Prices come straight from Base mainnet.** The app reads Chainlink total-return NAV feeds
  (`latestRoundData` / `getRoundData`) and the B20 `uiMultiplier()` of each token through `Multicall3`
  with a public RPC. One request fetches hundreds of rounds, so charts and "wind back the clock" duels are cheap.
- **The dividend badge is onchain too.** A multiplier above 1 means the token has reinvested a distribution
  (Apple, Alphabet, Meta and Nvidia at the time of writing); SanDisk shows a split (8x).
- **Baskets live in the URL** (`#/b/<base64url JSON>`): tickers, weights and the start prices at creation.
- **Runtime discovery.** If the public Tokenized Stocks API is reachable, stocks that got a feed after the
  baked snapshot are added automatically. If it is not reachable, the baked list is used.
- NAV feeds run 24/5: they update nearly round the clock from Sunday 20:00 to Friday 20:00 New York time
  and hold the last close in between (and on holidays). The status pill follows that calendar.
- A basket starts at the moment it is built, on open days and paused ones alike. Built while the feeds are
  paused (weekend, holiday), its line stays flat and its return 0 until trading reopens.
- **One logo everywhere.** The mark is the project's own logo (`logo.jpeg`). Its gold ring, cut out into
  `logo-mark.png`, sits in the header, is the tab icon (and, with `apple-touch-icon.png`, the home-screen icon)
  and is drawn on the shareable card. The whole logo opens "About & prices", and `og.png` is the image shown
  in link previews.
- **Stock logos are the official ones.** The Tokenized Stocks API serves an icon for every stock ("Get token icon").
  The 13 baked stocks carry theirs in `logos/` (one file per symbol), and a stock discovered at runtime takes the
  `icon_url` the same API returns for it. Every logo lies over the coloured circle with the stock's first letter,
  which is what shows until the logo has arrived, when there is none, and when one fails to load.
- **Everything fills the screen.** The stock list lays its tiles out in rows that are the full width of the page
  and together its full height; only a screen too small for that scrolls. In the basket every holding is a block
  as tall as its share, next to a block for the cash that is not allocated. The race screen shares its height
  between the card, the chart and the actions, and the leaderboard table stands in the middle of the room it
  does not need.
- **Type.** Inter for the interface (the fallback Base lists for its own brand face) and Bricolage Grotesque
  for headlines. Both are open fonts under the SIL Open Font License; the files live in `fonts/` with their
  licences, so the site loads them from itself and from no third party.
- **One screen, no page scroll.** The app is a shell that fills the window: a bar, the price tape, whichever screen
  is open (build, race or leaderboard) and a one-line foot. Nothing on the page scrolls; only a list that outgrows
  the room does (stocks, holdings, leaderboard rows). Creating a basket swaps the builder for the race; answering a
  challenge brings the builder back with the challenger's name on it. On a phone the builder shows one step at a
  time (the stocks, then the basket) behind a button at the foot of the screen. The full disclaimer sits behind
  "About & prices".
- **One design system across every screen.** The stylesheet starts from a set of tokens in `:root`: seven type
  sizes in steps of about 1.25 (12 to 48 px), three weights (400 to read, 600 to emphasise, 700 to announce),
  a scale of corner radii and a 4/8 px scale of distances. Everything sits on one 1120 px column, controls that
  share a row share a height, numbers are right-aligned and tabular, borders are a hairline of white, and the
  blue accent appears at most twice on any screen (the main call to action and a highlighted row). Green and red
  only ever mean up and down.
- **Readable and operable by default.** Text pairs keep a contrast of at least 4.5:1, nothing interactive is
  smaller than 24 px, every control shows a focus ring from the keyboard, each screen has one `h1`, images and
  icon-only buttons carry labels, the price tape can be paused, and `prefers-reduced-motion` switches all
  movement off.
- **Icons are outlines, never emoji.** Investor personalities, badges, the winner's crown and the tape control
  come from one set of line icons (Lucide, ISC licence) stored as path data in `index.html`. The page draws them
  as inline SVG and the shareable card draws the same outlines on its canvas.
- **Every state is designed.** The builder explains inline while Base nodes are unreachable, the basket panel
  has an empty state, and the leaderboard has designed waiting, empty, failed, stale and "nothing matches" states.

- **Transactions carry the project's Builder Code.** A save is the only transaction the site sends, and its calldata
  ends with an ERC-8021 suffix that names the project (`BUILDER_CODE` in `index.html`, from Base Dashboard), so Base
  attributes that onchain activity to the app. While the code is empty no suffix is sent. The contract ignores the
  suffix: it reads its payload by the length the site declares.
- **The leaderboard is on Base.** `contracts/BasketBoard.sol` keeps the newest 500 saved baskets. Saving costs
  the saver a fraction of a cent of gas, paid from their own wallet. Reading is free: the site pulls the whole
  board through `Multicall3` on a public RPC, so there is no server and no indexer. Each basket's return is
  computed against the live onchain NAV prices. `BasketBoard` is deployed on Base mainnet at
  `0xc2a847b3923c76b979250b385a8a9f56857888b3` (`contracts/deployment.json`).

Token and feed addresses are taken from the "List Tokenized Stocks" page on docs.base.org (snapshot synced 2026-11-23).

## Run locally

```
python -m http.server 8080
```

then open http://localhost:8080 . Opening the file directly also works in most browsers,
but challenge links only make sense once the site is deployed, and a card that carries the logo
can be downloaded only when the site is served over http.

## Deploy (GitHub Pages)

1. Create an **empty, public** repository on GitHub (no README, no .gitignore, no license).
2. Push this folder's `main` branch:
   `git remote add origin git@github.com:<your-name>/basket-battle.git && git push -u origin main`
3. That is all. `.github/workflows/pages.yml` publishes the `main` branch on every push and switches Pages
   on by itself. The site is live at `https://<your-name>.github.io/basket-battle/` a minute or two later.
   If the first run fails with "Get Pages site failed", open the repository's Settings -> Pages once and
   set Source to "GitHub Actions".

`og.png` is the image shown in link previews, and the `og:image` tag of `index.html` holds the live address
of the site; change it if the repository is renamed.

Any other static host works too, because there is nothing to build (Netlify Drop, Vercel, ...).

## Submit

1. Record a 1–2 minute demo (Loom or similar): build a basket, download the card, open the challenge link,
   build the counter-basket, show the head-to-head chart. Record outside the weekend pause
   (Friday 20:00 – Sunday 20:00 ET) so prices are visibly moving.
2. Post the video publicly on X and tag `@buildonbase`.
3. Fill in the quest submission form with the link to that post and the live site.
