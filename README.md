# Literary Lexical Diversity

An R analysis adapted from DSCI 784 text-mining coursework comparing two novels by Jane Austen and two by Herman Melville.

## Method

The script identifies chapter headings, lowercases and tokenizes text, and calculates chapter-level type-token ratios and mean word frequency. It compares their correlation and calculates Yule's K for each book.

## Results

| Book | Yule's K | Chapter TTR–mean correlation |
| --- | ---: | ---: |
| Pride and Prejudice | 79.37 | -0.980 |
| Sense and Sensibility | 80.49 | -0.987 |
| Omoo | 108.34 | -0.992 |
| Moby Dick | 93.02 | -0.967 |

Lower Yule's K indicates less concentration of repeated words under this tokenization. TTR depends on text length, and these measures alone cannot establish differences in literary quality.

See [the book summary](book_summary.csv) and [chapter chart](ttr_by_chapter.png).

## Run

From the repository root, run `Rscript lexical_diversity.R`. The script uses base R and writes new outputs to `results/`.

## Texts

The included historical novels are public-domain works by Jane Austen and Herman Melville, supplied with the coursework. Chapter detection follows the formats in these specific text files. Other editions may require different patterns.
