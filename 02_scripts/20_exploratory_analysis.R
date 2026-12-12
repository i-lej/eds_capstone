#This script makes an explorstory analysis to calculate and explore 
#the preprocessed data obtained in previous phase



# Annual statistics per station
# coverage = % of valid hours over the 8760 hours of 2025
no2_annual_2025 <- no2_mad_2025 %>%
  group_by(station_name, station_type) %>%
  summarise(
    annual_mean = round (mean(concentration, na.rm = TRUE)), # mean concentration is rounded to 0 decimals
    max_hourly  = max(concentration, na.rm = TRUE),
    n_valid     = sum(!is.na(concentration)),
    coverage    = n_valid / 8760 * 100 # We have to check if the coverage is enough, otherwise results may not be valid
  )


no2_annual_2025


# Plot annual means by station
ggplot(no2_annual_2025,
       aes(x = station_name,
           y = annual_mean,
           fill = station_type)) + # So that we can fill the different bars by station type
  geom_col(width = 0.75) +
  geom_text(  # We want to add the number of the annual mean by station so it can be easy to read and interpret
    aes(label = annual_mean),
    hjust =-0.3, # We want it to appear to the right
    size = 3,
    color = "grey40" 
    ) +
  coord_flip() + # Instead of the x axis being the stations, since the names were long and hard to read, we flip it
  scale_fill_manual( # Change the color of the bars
    values = c(
      "Background" = "#A8D5BA",  # Light green
      "Traffic" = "#A7C7E7"      # Light blue
    )
  ) +
  labs(
    title = "Annual mean NO2 concentrations in Madrid (2025)",
    x = NULL,
    y = "NO2 (µg/m³)",
    fill = "Station type"
  ) +
  theme_minimal() +
  theme(
    axis.text.y = element_text(size = 9),
    legend.position = "bottom", 
    panel.grid.major.y = element_blank() # To make it cleaner
  )

# Use English for day and month names in plots created with openaire package
Sys.setlocale("LC_TIME", "English")

# Convert UTC to local time for temporal profiles 
no2_local <- no2_mad_2025 %>%
  mutate(date = with_tz(date, "Europe/Madrid"))

# Temporal variation of NO2 by station type (hour, weekday, month)
timeVariation(no2_local,
              pollutant = "concentration",
              group     = "station_type",
              ylab      = "NO2 (µg/m³)")

calendarPlot(no2_local, pollutant = "concentration", year = 2025)
