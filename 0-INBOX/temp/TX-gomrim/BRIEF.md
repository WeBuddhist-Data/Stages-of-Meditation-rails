# Brief: map root sentences onto a Tibetan commentary (for transclusion)

Folder: `C:/Users/LENOVO/Obside/Stages-of-Meditation-rails/0-INBOX/temp/TX-gomrim/`
You get commentary number k (1, 2, 3) and part p (1, 2).

## Inputs (read only)
- `s{k}p{p}.txt` — root text sentences, `S<no> ^<block>| <sentence>`. `^x1` = title lines without a block ID.
- `n{k}p{p}.txt` — the commentary, cut after every shad: `L<line>.<n>| <clause>`. **Read ALL of it, in order**, in chunks small enough that nothing is truncated (Read with offset/limit, about 150-250 lines per call).
- `a{k}p{p}.txt` — automatic verbatim-match hints: `S<no>(^block,syllables) => L<line>.<n>(matched syllables)`. Hints only: they miss paraphrases and include stray repeats.
- `toc{k}.txt` — the commentary's own sa bcad tree with `[L<line>]` pointers. **Follow it closely.**

## Task
Divide the root sentences into consecutive units and say, for each unit, where in the commentary it goes: the unit is transcluded immediately BEFORE that clause, i.e. directly above the passage that explains it.

## Rules
1. Units cover every root sentence of your part's range, in order, contiguous, no gaps, no overlaps. Insertion points never go backwards (several units may share one point).
2. Judge by the commentary's words and meaning: the root unit must be what the passage below actually explains. Root words quoted or glossed there must be inside that unit.
3. The insertion point is the START of the passage explaining the unit, including its sa bcad opener: if a sentence like «གཉིས་པ་…ལ་གསུམ་སྟེ…» or «དང་པོ་ནི།» introduces it, insert before that sentence, never between the opener and the explanation.
4. Never separate a clause from its own sentence. The clause just before your point must end a sentence (normally «། །»), never a comma-like single shad in the middle of a phrase, a list or a quotation.
5. Where a new sa bcad node opens and it explains new root text, start a new unit there.
6. Keep a whole root block (same ^N) together when the commentary explains it in one continuous passage. Split a block only where a new sa bcad node opens inside it, or the commentary explains its sentences in separate places. Do not fragment into single sentences without reason.
7. Commentary passages that explain no root text (outline lists, general-meaning discussions, summary verses, long citations) get nothing; put the root unit where its own explanation begins.
8. Never invent: if you cannot tell, give your best point and mark it `check` with a short reason.

## Range
Part 1: start at S1 and stop at the last root sentence explained within your commentary file (sentences after that belong to part 2).
Part 2: start at the first root sentence explained within your commentary file (earlier sentences in your s-file belong to part 1) and continue to the end.

## Output (the only file you write)
`u{k}p{p}.tsv`, UTF-8, one unit per line, TAB-separated, no header:
`<first S no>	<last S no>	L<line>.<n>	<toc number>	ok|check	<short note, may be empty>`
Numbers without the «S». If a root sentence is nowhere explained, still include it in the neighbouring unit and mark `check`.

Do not edit any other file, do not touch `1-SOURCES`, do not run git. Reply with at most 10 lines: units written, first and last S, number of `check` rows and what they are about.
