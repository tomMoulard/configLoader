---
name: clipboard
description: >
  Put text on the user's macOS clipboard with pbcopy. Use when the user runs
  /clipboard, or says "add this to my clipboard", "copy this", "put that in my
  clipboard". With no argument, copy the copy-ready text from the previous
  reply (a drafted message, a command, a snippet). With an argument, copy what
  the argument names or contains.
argument-hint: "[what to copy, empty = the last drafted text]"
---

# clipboard

Put one piece of text on the clipboard, then stop.

## Choose the text

The arguments are: `$ARGUMENTS`

1. If the arguments are empty, copy the copy-ready text of your previous reply.
   That is the one fenced code block of the reply: a drafted message, a
   command, a snippet. Copy the content of the block, without the fence lines
   and without the language tag.
2. If the previous reply has several fenced blocks, copy the one that is the
   deliverable (the draft, the final command). If you cannot tell which one,
   ask the user which block, and quote the first line of each.
3. If the previous reply has no fenced block, copy the whole reply text.
4. If the arguments describe a thing ("the PR description", "the second
   command", "the call id"), copy that thing from the conversation.
5. If the arguments are literal text, copy that text as is.

Copy the text byte for byte. Do not reword it, reformat it, add a greeting, or
fix it. If the user wants a change, they ask for it before /clipboard.

## Copy it

Use a quoted heredoc, so the shell does not expand `$`, backticks or `\`.
Choose a delimiter that does not appear in the text.

```bash
cat <<'CLIPBOARD_EOF_7f3a' | pbcopy
<the text>
CLIPBOARD_EOF_7f3a
pbpaste | head -c 80; echo; pbpaste | wc -l
```

Use `printf %s` piping instead of the heredoc only when the text must not end
with a newline (for example a single token such as an ID or a URL):

```bash
printf %s 'the-token' | pbcopy
```

If `pbcopy` is missing (Linux), use `wl-copy`, then `xclip -selection
clipboard`.

## Report

Reply in one sentence: what is on the clipboard (name it, give the first words
and the line count from `pbpaste | wc -l`). Do not repeat the text. Do not
send, post or paste it anywhere else.
