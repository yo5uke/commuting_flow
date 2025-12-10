library(tidyverse)
library(duckplyr)
library(readxl)
library(here)

`%notin%` <- function(x, y) {
  !(x %in% y)
}

seirei_ward <- read_csv(here("data", "others", "seirei_ward.csv")) |>
  select(id_muni2020, id_ward2020) |>
  distinct()
id_ward <- seirei_ward |>
  pull(id_ward2020)
id_muni <- seirei_ward |>
  pull(id_muni2020)

hokkaido_03 <- read_xlsx(
  here("data", "raw", "2020", "e03-01-01.xlsx"),
  na = "-",
  skip = 9
) |>
  select(
    pref_name = 3,
    muni_name = 4,
    working_type = 6,
    working_pref_name = 8,
    working_muni_name = 9,
    total = 10,
    age_15_plus = 11,
    workers_15_plus = 12,
    students_15_plus = 13,
    students = 14
  ) |>
  separate_wider_delim(
    pref_name,
    delim = "_",
    names = c("pref_code", "pref_name")
  ) |>
  separate_wider_delim(
    muni_name,
    delim = "_",
    names = c("muni_code", "muni_name")
  ) |>
  separate_wider_delim(
    working_type,
    delim = "_",
    names = c("working_type_code", "working_type_name")
  ) |>
  separate_wider_delim(
    working_pref_name,
    delim = "_",
    names = c("working_pref_code", "working_pref_name")
  ) |>
  separate_wider_delim(
    working_muni_name,
    delim = "_",
    names = c("working_muni_code", "working_muni_name")
  ) |>
  filter(working_type_code %in% c("01", "02", "03"))

od_data <- hokkaido_03 |>
  mutate(across(
    c(
      working_pref_code,
      working_pref_name,
      working_muni_code,
      working_muni_name
    ),
    \(x) {
      if_else(
        working_type_code == "01",
        get(str_remove(cur_column(), "^working_")),
        x
      )
    }
  )) |>
  filter(
    !str_ends(muni_code, "000"),
    !str_ends(working_muni_code, "000"),
    muni_code %notin% id_muni,
    working_muni_code %notin% id_muni
  ) |>
  left_join(
    seirei_ward,
    by = c("muni_code" = "id_ward2020")
  ) |>
  mutate(origin = coalesce(id_muni2020, muni_code)) |>
  select(-id_muni2020) |>
  left_join(
    seirei_ward,
    by = c("working_muni_code" = "id_ward2020")
  ) |>
  mutate(destination = coalesce(id_muni2020, working_muni_code)) |>
  select(-id_muni2020) |>
  summarise(
    commuters_total = sum(total, na.rm = TRUE),
    commuters_age_15_plus = sum(age_15_plus, na.rm = TRUE),
    commuters_workers_15_plus = sum(workers_15_plus, na.rm = TRUE),
    commuters_students_15_plus = sum(students_15_plus, na.rm = TRUE),
    commuters_students = sum(students, na.rm = TRUE),
    .by = c(origin, destination)
  ) |>
  arrange(origin, destination)

od_matrix_total <- od_data |>
  select(origin, destination, commuters_total) |>
  pivot_wider(
    names_from = destination,
    values_from = commuters_total,
    values_fill = 0
  ) |>
  arrange(origin)
