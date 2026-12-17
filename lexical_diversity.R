# Chapter-level lexical diversity analysis, adapted from DSCI 784 coursework.
dir.create("results", showWarnings = FALSE)
books <- data.frame(
  title = c("Pride and Prejudice", "Sense and Sensibility", "Omoo", "Moby Dick"),
  file = c("Pride_and_Prejudice.txt", "Sense_and_Sensibility.txt", "Omoo.txt", "Moby_Dick.txt"),
  pattern = c("^\\s*CHAPTER\\s+[IVXLCDM]+\\.", "^\\s*CHAPTER\\s+[0-9]+\\b",
              "^\\s*CHAPTER\\s+[IVXLCDM]+\\.", "^\\s*CHAPTER\\s+[0-9]+\\."),
  stringsAsFactors = FALSE
)
tokenize <- function(lines) {
  words <- unlist(strsplit(tolower(paste(lines, collapse = " ")), "\\W"))
  words[nzchar(words)]
}
analyze <- function(title, file, pattern) {
  lines <- readLines(file, warn = FALSE, encoding = "UTF-8")
  starts <- grep(pattern, lines, ignore.case = TRUE, perl = TRUE)
  if (!length(starts)) stop("No chapter headings found in ", file)
  ends <- c(starts[-1] - 1L, length(lines))
  chapters <- lapply(seq_along(starts), function(i) {
    if (starts[i] >= ends[i]) return(character())
    tokenize(lines[(starts[i] + 1L):ends[i]])
  })
  chapters <- Filter(function(x) length(x) > 0L, chapters)
  metrics <- do.call(rbind, lapply(seq_along(chapters), function(i) {
    counts <- table(chapters[[i]])
    data.frame(title = title, chapter = i, tokens = sum(counts),
               types = length(counts), ttr = 100 * length(counts) / sum(counts),
               mean_frequency = mean(counts))
  }))
  counts <- as.numeric(table(unlist(chapters, use.names = FALSE)))
  n <- sum(counts)
  summary <- data.frame(title = title, chapters = nrow(metrics), tokens = n,
                        ttr_mean_correlation = cor(metrics$ttr, metrics$mean_frequency),
                        yules_k = 10000 * (sum(counts^2) - n) / n^2)
  list(chapters = metrics, summary = summary)
}
analyses <- lapply(seq_len(nrow(books)), function(i) {
  analyze(books$title[i], books$file[i], books$pattern[i])
})
chapters <- do.call(rbind, lapply(analyses, `[[`, "chapters"))
summary <- do.call(rbind, lapply(analyses, `[[`, "summary"))
write.csv(chapters, "results/chapter_metrics.csv", row.names = FALSE)
write.csv(summary, "results/book_summary.csv", row.names = FALSE)
png("results/ttr_by_chapter.png", width = 1200, height = 800, res = 120)
par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))
for (title in books$title) {
  d <- chapters[chapters$title == title, ]
  plot(d$chapter, d$ttr, type = "l", col = "#236B8E", main = title,
       xlab = "Chapter", ylab = "Type-token ratio (%)")
}
dev.off()
print(summary)
