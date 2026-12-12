# Environmental Data Science Capstone Project – Yale University

## Exploring Air Quality Patterns in European Cities

### Summary
In 2024, the European Union adopted Directive (EU) 2024/2881, establishing stricter ambient air quality standards to improve the protection of human health and the environment.
This project aims to explore spatial and temporal patterns in urban air quality across different European cities, using hourly measurements from air quality monitoring stations.
The analysis focuses on identifying similarities and differences in pollutant concentrations between monitoring stations, cities and time periods.
The initial phase focuses on NO2 and PM2.5 concentrations recorded in Madrid during 2025. The project is intended to be expanded to additional years and European cities.

Research question: How do NO2 and PM2.5 concentrations vary across urban air quality monitoring stations, and what spatial and temporal patterns can be identified and compared between European cities?

### Background
Air quality varies depending on factors such as emission sources, urban characteristics, meteorological conditions and the location of monitoring stations.
Understanding these variations can help identify differences between urban environments and provide useful information for air quality assessment.
This project uses environmental data analysis techniques to explore these patterns and compare monitoring results.

### Data sources

The analysis uses publicly available hourly air quality monitoring data published by national or local authorities.
Current dataset:
- Spain: Hourly NO2 and PM2.5 concentrations from Spain's air quality monitoring network (2025): https://www.miteco.gob.es/es/calidad-y-evaluacion-ambiental/temas/atmosfera-y-calidad-del-aire/evaluacion-y-datos-de-calidad-del-aire/datos/datos-historicos.html?ct=1797082036613

Potential future datasets:
- France: Air quality monitoring data (TBD).
- Other European countries and cities (TBD).

### Repository structure
01_data: Raw and processed air quality datasets. - Raw data files are provided in compressed format and should be extracted before running the preprocessing script.

02_scripts: R scripts for preprocessing and exploratory analysis.

03_results: Figures and preliminary analysis results.

04_docs: Supporting documentation on data formats.

### Methodology

Data preprocessing and exploratory analysis were performed using R and RStudio. The initial preprocessing included filtering Madrid's monitoring stations, joining station metadata, translating station classifications into English, reshaping hourly measurements into long format, and preparing date-time variables.

Preliminary exploratory analysis was carried out using tidyverse, ggplot2 and openair, including annual mean concentrations and visualizations of temporal variations.

### Preliminary results and limitations

The initial analysis focuses on NO2 and PM2.5 concentrations in Madrid during 2025.

Preliminary results include annual mean NO2 concentrations by monitoring station and exploratory visualizations of temporal variations.

The current analysis is limited to one year and one city. Future work may include additional years, European cities and more detailed spatial and temporal comparisons.

At the time of data collection, the European Environment Agency (EEA) data platform was unavailable. This platform would have provided a more centralized source of European air quality data, making it easier to incorporate additional cities and years into the analysis. As a result, data had to be collected directly from national sources, which may use different formats and structures. This requires a more complex data cleaning and harmonization process, particularly when combining datasets from different countries.
