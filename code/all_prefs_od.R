library(tidyverse)
library(duckplyr)
library(fs)
library(readxl)
library(here)

`%notin%` <- function(x, y) {
  !(x %in% y)
}

seirei_ward <- read_csv(here("data", "others", "seirei_ward.csv")) |>
  select(ends_with("2020")) |>
  distinct()
id_ward <- seirei_ward |>
  pull(id_ward2020)
id_muni <- seirei_ward |>
  pull(id_muni2020)

all_prefs_xlsx <- dir_ls(
  here("data", "raw", "2020"),
  regexp = "/e03-.+-01.xlsx$"
)

all_prefs <- map_dfr(all_prefs_xlsx, \(file_path) {
  read_xlsx(
    file_path,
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
    filter(working_type_code %in% c("01", "02"))
})

all_prefs_od <- all_prefs |>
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
  left_join(seirei_ward, by = c("muni_code" = "id_ward2020")) |>
  mutate(
    origin_muni_id = coalesce(id_muni2020, muni_code),
    origin_muni_name = coalesce(name_muni2020, muni_name),
    origin_pref_id = pref_code,
    origin_pref_name = pref_name
  ) |>
  select(-c(name_muni2020, name_ward2020, id_muni2020)) |>
  left_join(seirei_ward, by = c("working_muni_code" = "id_ward2020")) |>
  mutate(
    destination_muni_id = coalesce(id_muni2020, working_muni_code),
    destination_muni_name = coalesce(name_muni2020, working_muni_name),
    destination_pref_id = working_pref_code,
    destination_pref_name = working_pref_name
  ) |>
  select(-c(name_muni2020, name_ward2020, id_muni2020)) |>
  summarise(
    commuters_total = sum(total, na.rm = TRUE),
    commuters_age_15_plus = sum(age_15_plus, na.rm = TRUE),
    commuters_workers_15_plus = sum(workers_15_plus, na.rm = TRUE),
    commuters_students_15_plus = sum(students_15_plus, na.rm = TRUE),
    commuters_students = sum(students, na.rm = TRUE),
    .by = c(
      origin_pref_id,
      origin_pref_name,
      origin_muni_id,
      origin_muni_name,
      destination_pref_id,
      destination_pref_name,
      destination_muni_id,
      destination_muni_name
    )
  ) |>
  arrange(
    origin_pref_id,
    origin_muni_id,
    destination_pref_id,
    destination_muni_id
  )

write_csv(all_prefs_od, here("output", "all_prefs_od_2020.csv"))
