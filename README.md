# Stronghold Crusader advisor sounds for Claude Code

*"Gold needed, my lord."*

A [Claude Code](https://claude.com/claude-code) plugin. Your advisor from **Stronghold Crusader**, or any of its 16 AI lords, speaks up when something happens in a Claude session. Each event gets lines that fit it: a permission request sounds like the treasury running dry, a finished task sounds like a won siege.

## Characters

| Voice | Name to use |
|---|---|
| Your advisor (default) | `advisor` |
| Arabian lords | `saladin` · `caliph` · `sultan` · `wazir` · `emir` · `nizar` |
| European lords | `richard` · `frederick` · `philip` · `sheriff` · `marshal` · `abbot` |
| Stronghold 1 villains | `rat` · `snake` · `pig` · `wolf` |
| A different lord each session | `random` |

To pick a voice inside Claude Code:

```
/stronghold-advisor:voice saladin
```

Run `/stronghold-advisor:voice` without a name to see the current voice and the full list. Your choice is saved in `~/.local/state/claude-advisor-sounds/character` and applies to all sessions.

Lords don't have lines for compacting or resuming a session, so the advisor still announces those.

### Example: Saladin

| Claude event | Saladin says |
|---|---|
| Permission requested | "I have need of supplies, is it possible for you to send the following goods to me?" |
| Claude asks a question | "I am in grave danger, my friend. I have great need of your help." |
| Task finished | "You fight well, my friend. You have struck a mighty blow for our cause." |
| API error | "The desert is no place for you. Go home, my friend. Go home." |
| Session start / end | "Welcome." / "Farewell." |

### How lord lines map to events

| Claude event | Crusader lords | Rat, Snake, Pig, Wolf |
|---|---|---|
| Permission requested | asks you for goods | pleads with you |
| Claude asks a question | asks you for help | pleads with you |
| Waiting for your input (idle) | taunts | taunts |
| Reply that took 10–30 s | a short agreement ("This is wise.", "Good plan!") | the messenger: "My master agrees." |
| Task finished (30 s or more) | congratulations, boasts, "we are winning", thanks | victory gloating |
| Tool failed | anger, nerves, refusals | anger |
| API error | pleading, "we are losing", gloating over your defeat | "…troops have been defeated" |
| Subagent spawned | "the goods/troops are sent", siege plans | "…troops are attacking" |
| Session start / end | greeting / farewell | greeting / farewell |

## What the advisor says

| Claude event | Advisor says (random pick) |
|---|---|
| Permission requested | "Gold needed." · "Not enough gold, my lord." · "More wood is needed." · "Not enough wood, my lord." · "More stone is needed." · "Recruits needed, Sire." |
| Claude asks a question (`AskUserQuestion`, MCP elicitation) | "A message, Lord." · "A message from your advisor." · "A message from your scribe." |
| Waiting for your input (idle) | "You have been playing a very long time, Sire." · "It's very late, Sire, aren't you tired?" · "What about a snack, my liege?" |
| Reply that took 10–30 s | "My master agrees." |
| Task finished (turn of 30 s or more) | "Victory!" · "We are victorious, Sire!" · "The enemy are vanquished." · "The castle has held firm." |
| Tool failed | "You can't do that, my lord." · "Can't place that there, my lord." · "Work halted, my lord." |
| API error | "You have been defeated." · "We are under attack." |
| Subagent spawned | "A peasant is on his way." |
| Compacting / compacted | "Saving." · "Loading." |
| Session start / resume / end | "Greetings, Sire. The desert awaits you." · "Game running." · "Retire, my lord." |

## Install

Inside Claude Code:

```
/plugin marketplace add skalican19/claude-stronghold-crusader-advisor-sounds
/plugin install stronghold-advisor@claude-advisor-sounds
```

Or from a shell:

```
claude plugin marketplace add skalican19/claude-stronghold-crusader-advisor-sounds
claude plugin install stronghold-advisor@claude-advisor-sounds
```

Restart Claude Code after installing, because plugin hooks only load when a session starts.

### Requirements

You need one of these audio players: `pw-play` (PipeWire), `paplay` (PulseAudio), `afplay` (macOS) or `ffplay` (FFmpeg). The script uses the first one it finds, in that order. Plain `aplay` won't work, because the clips are the game's original IMA ADPCM files and `aplay` can't decode them.

On Windows nothing extra is needed: when hooks run in Git Bash, the script plays clips through the built-in Windows Media player via PowerShell.

## Settings

Set these as environment variables, or under `env` in `~/.claude/settings.json`:

| Variable | Effect |
|---|---|
| `ADVISOR_SOUNDS=off` | Mute all voices |
| `ADVISOR_CHARACTER=rat` | Pick the voice. This overrides `/stronghold-advisor:voice`. |
| `ADVISOR_VOLUME=0.5` | Volume from 0.0 to 1.0. `paplay` ignores it. |
| `ADVISOR_ACK_TURN=10` | Replies shorter than this many seconds stay silent. The default is 10. |
| `ADVISOR_MIN_TURN=30` | Turns of at least this many seconds get the task-finished line. Turns between the two limits get a short acknowledgement. The default is 30. |

A new line cuts off one that is still playing, so lines never pile up.

## Customising

- `plugin/hooks/hooks.json` decides which category plays on which Claude Code event.
- `sounds.map` decides which game clips each character uses for each category. Each line is `character  category  file`.
- `transcripts.tsv` lists every advisor and lord line in the game with an automatic transcript, so you can find others you like.

To rebuild the sounds from your own copy of the game, edit `sounds.map` and run:

```
./extract.sh "/path/to/Stronghold Crusader Extreme"
```

A new character name in `sounds.map` becomes a new voice automatically.

## Layout

```
.claude-plugin/marketplace.json   marketplace manifest
plugin/
  .claude-plugin/plugin.json      plugin manifest
  hooks/hooks.json                event → category wiring
  scripts/play.sh                 plays a random clip in the chosen voice
  scripts/voice.sh                lists / sets the voice
  skills/voice/SKILL.md           the /stronghold-advisor:voice command
  sounds/<character>/<category>/*.wav
sounds.map                        character + category → game file mapping
extract.sh                        rebuilds plugin/sounds from a game install
transcripts.tsv                   transcripts of advisor and lord lines
```

## Disclaimer

Stronghold Crusader and its voice recordings are © Firefly Studios. This is an unofficial fan project, not affiliated with or endorsed by Firefly Studios or Anthropic. If you own the rights and want the audio removed, open an issue and it will be replaced with the extraction-only setup.
