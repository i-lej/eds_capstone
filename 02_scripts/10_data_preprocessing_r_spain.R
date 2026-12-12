
#Fisrt of all, we create the folders
#dir.create("01_data")
#dir.create("01_data/01_raw")
#dir.create("01_data/02_processed")
#dir.create("02_scripts")
#dir.create("03_results")
#dir.create("03_results/01_figures")
#dir.create("03_results/02_tables")


#Before anuthing else, we have to install all packages needed. 
#If the packages are already installed, comment "install.packages"
#install.packages("tidyverse")
#install.packages("openair")
#install.packages("readxl")

#Load required packages
library (tidyverse)
library (openair)
library (readxl)

# DATA IMPORT

#Import hourly concentrations for Madrid
no2_spain_2025_raw  <- read_delim("01_data/01_raw/NO2_HH_2025.csv",  delim = ";")
pm25_spain_2025_raw <- read_delim("01_data/01_raw/PM25_HH_2025.csv", delim = ";")

# Import metadatas
stations_spain <- read_excel("01_data/01_raw/Metainformacion_2025.xlsx", sheet = "METAINFORMACIÓN_2025")

# Inspect dataset dimensions, names and data types
dim (no2_spain_2025_raw)
dim (pm25_spain_2025_raw)
glimpse (no2_spain_2025_raw)
glimpse (pm25_spain_2025_raw)
stations_spain %>%
  count(N_RED, sort = TRUE)

#select only the stations we are going to use, that is, the data from the city of Madrid
#We will also change its classification into english
stations_mad <- stations_spain %>%
  filter(N_RED == "Ayto Madrid") %>%
  arrange(NOMBRE)

stations_mad <- stations_mad %>%
  mutate(
    TIPO_ESTACION = case_when(
      TIPO_ESTACION == "TRAFICO" ~ "Traffic",
      TIPO_ESTACION == "FONDO" ~ "Background",
      TIPO_ESTACION == "INDUSTRIAL" ~ "Industrial",
      TRUE ~ TIPO_ESTACION
    ),
    TIPO_AREA = case_when(
      TIPO_AREA == "URBANA" ~ "Urban",
      TIPO_AREA == "SUBURBANA" ~ "Suburban",
      TIPO_AREA == "RURAL" ~ "Rural",
      TRUE ~ TIPO_AREA
    )
  )  %>%
  select(PROVINCIA, MUNICIPIO, ESTACION,          # join keys (kept in Spanish for the moment, will translate later)
         station_code = COD_LOCAL,
         station_name = NOMBRE,
         station_type = TIPO_ESTACION,
         area_type    = TIPO_AREA,
         latitude     = LATITUD_G,
         longitude    = LONGITUD_G,
         altitude     = ALTITUD) 

# Check translated categories
stations_mad %>%
  count(station_type, area_type)

# Identify stations with NO2 measurements
no2_spain_2025_raw %>%
  filter(PROVINCIA == 28, MUNICIPIO == 79) %>%
  distinct(ESTACION) %>%
  arrange(ESTACION)

# Identify stations with PM2.5 measurements
pm25_spain_2025_raw %>%
  filter(PROVINCIA == 28, MUNICIPIO == 79) %>%
  distinct(ESTACION) %>%
  arrange(ESTACION)

# Check PM2.5 stations against Madrid station metadata
# If equals 0, that means it corresponds

pm25_spain_2025_raw %>%
  filter(PROVINCIA == 28, MUNICIPIO == 79) %>%
  distinct(PROVINCIA, MUNICIPIO, ESTACION) %>%
  anti_join(
    stations_mad,
    by = c("PROVINCIA", "MUNICIPIO", "ESTACION")
  )

# Check NO2 stations against Madrid station metadata

no2_spain_2025_raw %>%
  filter(PROVINCIA == 28, MUNICIPIO == 79) %>%
  distinct(PROVINCIA, MUNICIPIO, ESTACION) %>%
  anti_join(
    stations_mad,
    by = c("PROVINCIA", "MUNICIPIO", "ESTACION")
  )

# Join NO2 measurements with Madrid station metadata

no2_mad_2025 <- no2_spain_2025_raw %>%
  filter(PROVINCIA == 28, MUNICIPIO == 79) %>%
  left_join(stations_mad, by = c("PROVINCIA", "MUNICIPIO", "ESTACION"))

# Join PM2.5 measurements with Madrid station metadata

pm25_mad_2025 <- pm25_spain_2025_raw %>%
  filter(PROVINCIA == 28, MUNICIPIO == 79) %>%
  left_join(stations_mad, 
            by = c("PROVINCIA", "MUNICIPIO", "ESTACION"))

# Transform hourly concentrations from wide to long format

no2_mad_2025 <- no2_mad_2025 %>%
  pivot_longer(
    cols = H01:H24,
    names_to = "hour",
    values_to = "concentration"
  )

pm25_mad_2025 <- pm25_mad_2025 %>%
  pivot_longer(
    cols = H01:H24,
    names_to = "hour",
    values_to = "concentration"
  )

# Build date-time 
# Hours in the raw data go from H01 to H24 and mark the end of each hourly period (UTC).
# We convert them to the START of the period (H01 = 00:00, H24 = 23:00),
# which is the convention used by openair, and keep all 24 hours within the same day.

# Final structure, identical for every pollutant so datasets can be combined later
final_cols <- c("date", "city", "country", "station_code", "station_name",
                "station_type", "area_type", "latitude", "longitude",
                "altitude", "pollutant", "concentration")

no2_mad_2025 <- no2_mad_2025 %>%
  mutate(
    hour          = as.numeric(str_remove(hour, "H")),   # "H01" -> 1
    concentration = as.numeric(concentration),           # make sure values are numeric
    date          = make_datetime(ANNO, MES, DIA, hour = hour - 1, tz = "UTC"),
    pollutant     = "NO2",
    city          = "Madrid",
    country       = "Spain"
  ) %>%
  select(all_of(final_cols))

pm25_mad_2025 <- pm25_mad_2025 %>%
  mutate(
    hour          = as.numeric(str_remove(hour, "H")),
    concentration = as.numeric(concentration),
    date          = make_datetime(ANNO, MES, DIA, hour = hour - 1, tz = "UTC"),
    pollutant     = "PM25",
    city          = "Madrid",
    country       = "Spain"
  ) %>%
  select(all_of(final_cols))

# We want to check if all transformations and renaming have been done correctly
range(pm25_mad_2025$date)
pm25_mad_2025 %>% count(station_code, date) %>% filter(n > 1)
sum(is.na(pm25_mad_2025$concentration))

range(no2_mad_2025$date)
no2_mad_2025 %>% count(station_code, date) %>% filter(n > 1)
sum(is.na(no2_mad_2025$concentration))

# Export processed data as csv
# Export cleaned hourly NO2 data
write_csv(
  no2_mad_2025,
  "01_data/02_processed/no2_mad_2025.csv"
)

# Export cleaned hourly PM2.5 data as csv
write_csv(
  pm25_mad_2025,
  "01_data/02_processed/pm25_mad_2025.csv"
)



