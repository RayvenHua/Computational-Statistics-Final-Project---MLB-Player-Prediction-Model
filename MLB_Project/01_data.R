library(baseballr)
library(tidyverse)
dir.create('data', showWarnings = FALSE)
dir.create('outputs', showWarnings = FALSE)
get_year <- function(year) {
  path <- file.path('data', paste0('batting_', year, '.csv'))
  if (file.exists(path)) return(read_csv(path, show_col_types = FALSE))
  x <- fg_batter_leaders(startseason = as.character(year), endseason = as.character(year), qual = '100', pos = 'np')
  if (is.null(x) || nrow(x) == 0) stop(paste('Download failed for', year, '- retry or export FanGraphs CSV to', path))
  write_csv(x, path)
  x
}

pick <- function(x, choices) {
  found <- intersect(choices, names(x))
  if (!length(found)) stop(paste('Missing column:', paste(choices, collapse = '/')))
  x[[found[1]]]
}
rate <- function(x) {
  if (is.character(x)) return(ifelse(grepl('%', x), parse_number(x)/100, parse_number(x)))
  as.numeric(x)
}
batting <- map_dfr(2018:2025, function(year) {
  x <- get_year(year)
  tibble(playerid = as.character(pick(x,c('playerid','IDfg','PlayerId'))),
         Name = pick(x,c('PlayerName','Name')), Season = year,
         Age = as.numeric(x$Age), PA = as.numeric(x$PA), HR = as.numeric(x$HR),
         AVG = as.numeric(x$AVG), OBP = as.numeric(x$OBP), SLG = as.numeric(x$SLG),
         OPS = as.numeric(x$OPS), BB_pct = rate(pick(x,c('BB_pct','BB%','BB_Pct'))),
         K_pct = rate(pick(x,c('K_pct','K%','K_Pct'))),
         wRC_plus = as.numeric(pick(x,c('wRC_plus','wRC+','wRC.'))))
})
write_csv(tibble(variable = names(batting), missing = colSums(is.na(batting))), 'outputs/missing_values.csv')
batting <- batting %>% distinct() %>% drop_na() %>% filter(PA >= 100)
if (anyDuplicated(batting[c('playerid','Season')])) stop('Duplicate player-season rows: inspect source for team splits.')

future <- batting %>% transmute(playerid, Season = Season - 1L, Next_wRC = wRC_plus)
model_data <- inner_join(batting, future, by = c('playerid','Season')) %>% mutate(Next_Season = Season + 1L)
stopifnot(nrow(model_data)>0, all(2019:2025 %in% model_data$Next_Season))
write_csv(batting, 'data/batting_clean.csv')
write_csv(model_data, 'data/model_data.csv')
print(count(model_data, Next_Season))
