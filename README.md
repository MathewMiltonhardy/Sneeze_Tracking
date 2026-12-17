# Sneeze_Tracking
Code used for analysing the data from tracking sneezes over the year. Tracking initially started in 2025 and is intended to be ongoing.

## Files and folders
`data` is the folder which contains the raw sneeze data which is recorded throughout the year in a spreadsheet. Within this folder there are subfolders for each year that data exists for.

`figures` contains figured, broken down into subfolders for each year data has been analysed. Within this, there is a folder named `aggregate` which contains figures based on the aggregate data for each year. For example, a folder inside `aggregate` titled `2026` will contain figures generated from the aggregate data from 2025 to 2026 inclusive.

`reports` contains the written reports that were created from the data and analyses within this repository.

`Graphical_Analysis.m` is a MATLAB file that contains a function of the same name which takes a year (and optionally a latest year) and generates graphs, summary statistics, and completes a linear regression on the data for the specified year (or for aggregate data up to the latest year).

`Generation.m` is the MATLAB code file that calls the `Graphical_Analysis.m` function file.
