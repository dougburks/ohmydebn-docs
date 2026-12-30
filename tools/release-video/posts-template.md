# OhMyDebn <version> announcement posts

<!--
The template for each release's posts.md, which lives with that release's
video in ~/git/ohmydebn-<version>-video/, outside the repositories: each
release's own wording isn't kept in git, so start from the previous
release's posts.md when it's still there, and from this when it isn't.

What every release's posts have in common:

- Lead with what readers gain, not the version number. The release's
  biggest New item usually leads; a release with news beyond OhMyDebn
  (4.16.0's lock screen vulnerability) can lead with that instead.
- Name features as users see them: menu paths and hotkeys, never script
  names or file paths. Match the release notes' wording and claim nothing
  they don't.
- Every post says in a sentence what OhMyDebn is, for readers who haven't
  heard of it, and names Omarchy, which people search for. Give the
  number of Omarchy themes this release ships (22 in 4.22.0), counted again
  each time, since Omarchy adds and removes themes: the folders under
  themes/ in the ohmydebn-themes-omarchy package. Don't say AI is
  included or built in: the assistants are optional installs. Say nothing
  that suggests OhMyDebn is a port of Omarchy or an official part of it.
- Every post links to the release's section of the release notes:
  https://ohmydebn.org/release-notes/#<version without dots>, such as
  #4160 for 4.16.0. A feature with its own page can link there too.
- Count every post against its limit before calling it done:
  - Bluesky: 300 characters. Count links in full, to be safe.
  - LinkedIn, X and Mastodon: 3,000 characters, LinkedIn's limit. The
    maintainer's X account allows long posts (280 characters without
    that) and so does their Mastodon server (most stop at 500).
  - The alt text: 1,500 characters, Mastodon's limit for a video's
    description (Bluesky allows 2,000).
- LinkedIn, X and Mastodon share one long post: what OhMyDebn is, for
  readers who haven't heard of it, the release's items as a list, and how
  to get it. Mastodon's copy ends with hashtags. The post opens with one
  sentence that names OhMyDebn and the release's biggest item, since
  LinkedIn and X cut a post off after a few lines (X at about 280
  characters). Not a separate catchy line above that: it reads as random
  before anyone knows what the post is about.
- The alt text describes what the video shows, in order, for someone who
  can't see it: no marketing, and no claims the video doesn't show.
-->

Video: `ohmydebn-<version>.mp4` (1920x1080, <length> s, H.264 with a silent audio track, <size> MB). Still: `ohmydebn-<version>-still.jpg`. <Anything about how the clips were recorded that a reader of the video should know, such as made-up passwords or a nested display.>

## LinkedIn, X and Mastodon

OhMyDebn <version> is out today with <the biggest item, and what it does for the reader, in the same sentence>.

OhMyDebn is a debonair Linux desktop for power users, inspired by Omarchy. It combines the stability of Debian or Ubuntu, the ease of use of the Cinnamon desktop, and the power of AI, containers and virtualization. Your choice of AI assistant is a hotkey away, and <number> Omarchy themes are included by default. It installs on <the supported distros, as installation.md lists them>.

New in this release:

- <Each New and Improvements item, in one or two sentences, with its menu path or hotkey.>
- Fixes: <the fixes users will notice, in one line>.
- Updated components: <names and versions, as the release notes list them>.

Already running OhMyDebn? Run ohmydebn-update. New here? Start at https://ohmydebn.org

Release notes: https://ohmydebn.org/release-notes/#<version without dots>

### Hashtags to add at the end on Mastodon

#Linux #Debian #Omarchy #Cinnamon <tags for the release's topics>

## Bluesky

<Headline: the release's biggest gain, in one sentence.>

<A few words on what else is in it, if they fit.>

An Omarchy-inspired desktop for Debian, Ubuntu, Mint and more, with AI a hotkey away and <number> Omarchy themes by default.

https://ohmydebn.org/release-notes/#<version without dots>

## Video description (alt text, for Mastodon and Bluesky)

A <length>-second look at OhMyDebn <version>, with captions and no sound. <Each scene in order: what's on screen, and what the caption says where it matters. Name colors and visible text; skip transitions.> It closes on OhMyDebn <short version> and ohmydebn.org.
