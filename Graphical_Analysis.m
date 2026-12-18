%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                CREATING SNEEZE GRAPHS AND STATS BY YEAR                 %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Input variables:
% - year: year for figure generation, must be a string. If wanting to
%          aggregate across all years, string must be "aggregate" and you
%          must also pass the variable lastestYear as well
% - lastestYear: most recent year for which data has been saved, must be a
%                 number format (int, double, etc)
%
% Outputs:
% - Graphs: 5 figures in total
%   - TimeDateSeverity: scatter plot with year on x-axis, time of day on 
%                        y-axis, and severity as a colour, and a line of
%                        best fit with confidence interval plotted as well
%   - CountWeekday: bar chart of sneezes occuring by weekday
%   - CountMonth: bar chart of sneezes occuring by month
%   - CountSeverity: bar chart of sneezes occuring by severity
%   - CountLocation: bar chart of sneezes occuring by location
% - Command Line: Summary statistics
%   - Whether outliers exist in the log data
%   - R-sqaured, significance, and model parameters for linear regression
%   - Total sneezes
%   - Date where most sneezes occured (only first instance)
%   - Weekday with most sneezes
%   - Month with most sneezes
%   - Location with most sneezes
%   - Average sneezes per day
%   - Average sneeze severity
%   - Most common number of sneezes per day (that is non-zero)
%   - Earliest time of a sneeze
%   - Latest time of a sneeze
%   - Proportion of days of the year where sneezes occured
%   - Longest streak of days where sneezes occured (only first instance)
%   - Longest streak of days where no sneezes occured (only first instance)

function Graphical_Analysis(year, latestYear)
%%%%%%%%%%%%%%%%%%%%%%%% Data and Variables %%%%%%%%%%%%%%%%%%%%%%%%
% Import Data
if year == "aggregate"
    % Get list of all known years
    years = (2025:latestYear).';

    % Initialise data arrays
    sneezeData = cell(length(years), 3); % cell array
    sneezeLog = [];
    sneezeTracker = [];
    
    % Get data for each year
    for i = 1:length(years)
        % Current year
        currentYear = string(years(i));

        % Add data to the cell array after reading from data files
        sneezeData{i, 1} = years(i);
        sneezeData{i, 2} = readtable("./data/" + currentYear + "/Log.csv");
        sneezeData{i, 3} = readtable("./data/" + currentYear + "/Tracker.csv");

        % Add data to the master log
        sneezeLog = [sneezeLog; sneezeData{i, 2}];
        sneezeTracker = [sneezeTracker; sneezeData{i, 3}];
    end
    
    % Set root for saving figures
    figureRoot = "./figures/" + year + "/" + latestYear;
    figureAppend = year + "_" + latestYear;
else
    % Read data from the data files
    sneezeLog = readtable("./data/" + year + "/Log.csv");
    sneezeTracker = readtable("./data/" + year + "/Tracker.csv");

    % Set latest year for figure file names
    latestYear = year;

    % Set root for saving figures
    figureRoot = "./figures/" + year;
    figureAppend = year;
end

% Define categorical variables as such
sneezeLog.Place = categorical(sneezeLog.Place);
sneezeLog.Severity = categorical(sneezeLog.Severity, [1 2 3 4 5], Ordinal=true);
sneezeTracker.Weekday = categorical(sneezeTracker.Weekday);
sneezeTracker.Month = categorical(sneezeTracker.Month);

% Reformat time to be hh:mm
sneezeLog.Time = duration(sneezeLog.Time, 'format', 'hh:mm');

% Relevel weekday and month categories
sneezeTracker.Weekday = reordercats(sneezeTracker.Weekday, ["Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday" "Sunday"]);
sneezeTracker.Month = renamecats(sneezeTracker.Month, ["January" "February", "March" "April" "May" "June" "July" "August" "September" "October" "November" "December"]);

% Set up formatting keys for consistent titles / labels
labelFormat = {"interpreter", "latex", "fontsize", 18};
titleFormat = {"interpreter", "latex", "fontsize", 20};

% Initialise figure counter
global numberFigures
numberFigures = 0;

%%%%%%%%%%%%%%%%%%%%%%%% Time / Date / Severity %%%%%%%%%%%%%%%%%%%%%%%%
% Set up figure
new_figure(); hold on;

% If doing just one year, plot the data
if year ~= "aggregate"
    splot = scatter(sneezeLog, "Date", "Time", "filled", ...
                     ColorVariable="Severity", HandleVisibility='off');

    % 5-number summary of data
    [IQR, Q1_Q3] = iqr(seconds(sneezeLog.Time));
    Q1 = Q1_Q3(1); Q3 = Q1_Q3(2);
    lowerInnerFence = Q1 - 1.5*IQR;
    lowerOuterFence = Q1 - 3*IQR;
    higherInnerFence = Q3 + 1.5*IQR;
    higherOuterFence = Q3 + 3*IQR;
    
    % Check for outliers
    if min(seconds(sneezeLog.Time)) < lowerInnerFence || ...
       max(seconds(sneezeLog.Time)) > higherInnerFence
       % If there is an outlier, say so
       fprintf("There are outliers, please investigate further. \n")
    
    % If no outliers, say so as well
    else
        fprintf("There are no outliers. \n")
    end

    % Linear regression
    % Find model for linear regression
    mdl = fitlm(datenum(sneezeLog.Date), seconds(sneezeLog.Time));
    
    % Get data to plot
    xRegression = min(datenum(sneezeLog.Date)):max(datenum(sneezeLog.Date));
    yRegression = mdl.Coefficients{1,1} + xRegression.*mdl.Coefficients{2,1};
    yRegression95Lower = yRegression - 1.96 * std(yRegression) / sqrt(length(yRegression));
    yRegression95Upper = yRegression + 1.96 * std(yRegression) / sqrt(length(yRegression));
    
    % Add regression line to the plot
    plot(datetime(xRegression,'ConvertFrom','datenum'), duration(0,0,yRegression), ...
          'r-', 'LineWidth', 2, 'DisplayName', "Line of Best Fit");
    plot(datetime(xRegression,'ConvertFrom','datenum'), duration(0,0,yRegression95Lower), ...
          'r:', 'LineWidth', 2, 'DisplayName', "95% Confidence Interval");
    plot(datetime(xRegression,'ConvertFrom','datenum'), duration(0,0,yRegression95Upper), ...
          'r:', 'LineWidth', 2, 'HandleVisibility','off');

% If aggregating, plot each year on top of each other
else
    % Create copy of the sneeze log
    timeDateSeverityLog = sneezeLog;

    % Get day and month data for every day
    days = day(sneezeLog.Date);
    months = month(sneezeLog.Date);

    % Set every year date to be in the same year (arbitrary)
    timeDateSeverityLog.Date = datetime(2025, months, days);
    
    % Plot the data
    splot = scatter(timeDateSeverityLog, "Date", "Time", "filled", ...
                     ColorVariable="Severity", HandleVisibility='off');

    % 5-number summary of data
    [IQR, Q1_Q3] = iqr(seconds(timeDateSeverityLog.Time));
    Q1 = Q1_Q3(1); Q3 = Q1_Q3(2);
    lowerInnerFence = Q1 - 1.5*IQR;
    lowerOuterFence = Q1 - 3*IQR;
    higherInnerFence = Q3 + 1.5*IQR;
    higherOuterFence = Q3 + 3*IQR;
    
    % Check for outliers
    if min(seconds(timeDateSeverityLog.Time)) < lowerInnerFence || ...
       max(seconds(timeDateSeverityLog.Time)) > higherInnerFence
       % If there is an outlier, say so
       fprintf("There are outliers, please investigate further. \n")
    
    % If no outliers, say so as well
    else
        fprintf("There are no outliers. \n")
    end

    % Linear regression
    % Find model for linear regression
    mdl = fitlm(datenum(timeDateSeverityLog.Date), seconds(timeDateSeverityLog.Time));
    
    % Get data to plot
    xRegression = min(datenum(timeDateSeverityLog.Date)):max(datenum(timeDateSeverityLog.Date));
    yRegression = mdl.Coefficients{1,1} + xRegression.*mdl.Coefficients{2,1};
    yRegression95Lower = yRegression - 1.96 * std(yRegression) / sqrt(length(yRegression));
    yRegression95Upper = yRegression + 1.96 * std(yRegression) / sqrt(length(yRegression));
    
    % Add regression line to the plot
    plot(datetime(xRegression,'ConvertFrom','datenum'), duration(0,0,yRegression), ...
          'r-', 'LineWidth', 2, 'DisplayName', "Line of Best Fit");
    plot(datetime(xRegression,'ConvertFrom','datenum'), duration(0,0,yRegression95Lower), ...
          'r:', 'LineWidth', 2, 'DisplayName', "95% Confidence Interval");
    plot(datetime(xRegression,'ConvertFrom','datenum'), duration(0,0,yRegression95Upper), ...
          'r:', 'LineWidth', 2, 'HandleVisibility','off');
end

% Model information
fprintf("R-squared: " + round(mdl.Rsquared.Ordinary, 2) + ", Adjusted R-squared: " + ...
         round(mdl.Rsquared.Adjusted, 2) +  "\n")
fprintf("Model p-Value: " + num2str(round(mdl.ModelFitVsNullModel.Pvalue, 5), "%0.5f") + "\n")
fprintf("Model intercept: " + round(mdl.Coefficients{1,1}, 5) + "\n")
fprintf("Model slope: " + round(mdl.Coefficients{2,1}, 5) + "\n")

% Cosmetics
currentAxis = gca;
currentAxis.FontSize = 12;
splot.SizeData = 40;
colormap(sort(abyss, 'descend'))
colBar = colorbar;
ylabel(colBar, "Severity of sneeze", labelFormat{:})
if year == "aggregate"
    xlabel("Progression of year (aggregate)", labelFormat{:})
    xlim([min(timeDateSeverityLog.Date)-3 max(timeDateSeverityLog.Date)+1.5])
else
    xlabel("Progression of year for " + year, labelFormat{:})
    xlim([min(sneezeLog.Date)-3 max(sneezeLog.Date)+1.5])
end
ylabel("Time of day of sneeze", labelFormat{:})
title("Sneezes by Time of Day with Severity", titleFormat{:})
yticks(duration(0,0,0):hours(3):duration(24,0,0))
ax = gca;
ax.XTickLabel = ax.XTickLabel;
legend(Location="southwest")

% Save figure
saveas(figure(numberFigures), figureRoot + "/TimeDateSeverity_" + figureAppend, 'epsc')

%%%%%%%%%%%%%%%%%%%%%%%% Count / Weekday %%%%%%%%%%%%%%%%%%%%%%%%
% Summarise data
weekdaySummary = pivot(sneezeTracker, Rows="Weekday", Method="sum", DataVariable="Number");

% Set up figure
new_figure()

% Plot data
bar(weekdaySummary.Weekday, weekdaySummary.sum_Number)

% Cosmetics
currentAxis = gca;
currentAxis.FontSize = 12;
title("Number of Sneezes by Day of Week", titleFormat{:})
xlabel("Day of the week", labelFormat{:})
ylabel("Number of sneezes", labelFormat{:})

% Save figure
saveas(figure(numberFigures), figureRoot + "/CountWeekday_" + figureAppend, 'epsc')

%%%%%%%%%%%%%%%%%%%%%%%% Count / Month %%%%%%%%%%%%%%%%%%%%%%%%
% Summarise data
monthSummary = pivot(sneezeTracker, Rows="Month", Method="sum", DataVariable="Number");

% Set up figure
new_figure()

% Plot data
bar(monthSummary.Month, monthSummary.sum_Number)

% Cosmetics
currentAxis = gca;
currentAxis.FontSize = 12;
title("Number of Sneezes by Month", titleFormat{:})
if year == "aggregate"
    xlabel("Month of the year", labelFormat{:})
else
    xlabel("Month of the year " + year, labelFormat{:})
end
ylabel("Number of sneezes", labelFormat{:})

% Save figure
saveas(figure(numberFigures), figureRoot + "/CountMonth_" + figureAppend, 'epsc')

%%%%%%%%%%%%%%%%%%%%%%%% Count / Severity %%%%%%%%%%%%%%%%%%%%%%%%
% Summarise data
severitySummary = pivot(sneezeLog, Rows="Severity", Method="count", DataVariable="Severity");

% Set up figure
new_figure()

% Plot data
bar(severitySummary.Severity, severitySummary.count)

% Cosmetics
currentAxis = gca;
currentAxis.FontSize = 12;
title("Number of Sneezes by Severity", titleFormat{:})
xlabel("Severity of sneeze (weak to violent)", labelFormat{:})
ylabel("Number of sneezes", labelFormat{:})

% Save figure
saveas(figure(numberFigures), figureRoot + "/CountSeverity_" + figureAppend, 'epsc')

%%%%%%%%%%%%%%%%%%%%%%%% Count / Location %%%%%%%%%%%%%%%%%%%%%%%%
% Summarise data
locationSummary = pivot(sneezeLog, Rows="Place", Method="count", DataVariable="Place");
locationSummary = sortrows(locationSummary, "count", "descend");
locationSummary.Place = reordercats(locationSummary.Place, string(locationSummary.Place));

% Set up figure
new_figure()

% Plot data
bar(locationSummary.Place, locationSummary.count)

% Cosmetics
currentAxis = gca;
currentAxis.FontSize = 12;
title("Number of Sneezes by Location", titleFormat{:})
xlabel("Location of sneeze", labelFormat{:})
ylabel("Number of sneezes", labelFormat{:})
ylim([0 1.15*locationSummary.count(2)])
text(1.6, 1.075*locationSummary.count(2), "$\leftarrow$ Continues to " + num2str(max(locationSummary.count)) + " sneezes", interpreter="latex", FontSize=12)

% Save figure
saveas(figure(numberFigures), figureRoot + "/CountLocation_" + figureAppend, 'epsc')

%%%%%%%%%%%%%%%%%%%%%%%% Assorted Statistics %%%%%%%%%%%%%%%%%%%%%%%%
% Total sneezes
totalSneezes = height(sneezeLog);
fprintf("Total Sneezes: " + num2str(totalSneezes) + "\n")

% Day of most sneezes
[mostSneezes.count, mostSneezes.index] = max(sneezeTracker.Number);
mostSneezes.date = sneezeTracker.Date(mostSneezes.index);
mostSneezes.day = sneezeTracker.Weekday(mostSneezes.index);
mostSneezes.month = sneezeTracker.Month(mostSneezes.index);
fprintf("Most Sneezes: " + string(mostSneezes.date) + " (a " + string(mostSneezes.day) + " in " + string(mostSneezes.month) + ") with " + num2str(mostSneezes.count) + " sneezes \n")

% Sneeziest day
[sneeziestDay.count, sneeziestDay.index] = max(weekdaySummary.sum_Number);
sneeziestDay.day = weekdaySummary.Weekday(sneeziestDay.index);
fprintf("Sneeziest Day: " + string(sneeziestDay.day) + " with " + num2str(sneeziestDay.count) + " sneezes \n")

% Sneeziest month
[sneeziestMonth.count, sneeziestMonth.index] = max(monthSummary.sum_Number);
sneeziestMonth.month = monthSummary.Month(sneeziestMonth.index);
fprintf("Sneeziest Month: " + string(sneeziestMonth.month) + " with " + num2str(sneeziestMonth.count) + " sneezes \n")

% Sneeziest location
sneeziestPlace.count = locationSummary.count(1);
sneeziestPlace.place = locationSummary.Place(1);
fprintf("Sneeziest Location: " + string(sneeziestPlace.place) + " with " + num2str(sneeziestPlace.count) + " sneezes \n")

% Average sneezes per day
averageSneezes = sum(sneezeTracker.Number) / height(sneezeTracker);
fprintf("Average Daily Sneezes: " + num2str(averageSneezes) + " \n")

% Average severity
averageSeverity = sum(double(sneezeLog.Severity)) / height(sneezeLog);
fprintf("Average Sneeze Severity: " + num2str(averageSeverity) + " \n")

% Most common sneezes per day
trackerForMode = sneezeTracker(sneezeTracker.Number ~= 0, :);
mostCommonCount = mode(trackerForMode.Number);
fprintf("Most Common (non-zero) Sneezes per Day: " + num2str(mostCommonCount) + " \n")

% Easliest sneeze
[earliestSneeze.time, earliestSneeze.index] = min(sneezeLog.Time);
earliestSneeze.date = sneezeLog.Date(earliestSneeze.index);
earliestSneeze.day = day(earliestSneeze.date, 'name');
earliestSneeze.month = month(earliestSneeze.date, 'name');
fprintf("Earliest Sneeze: " + string(earliestSneeze.date) + " (a " + string(earliestSneeze.day) + " in " + string(earliestSneeze.month) + ") at " + string(earliestSneeze.time) + " \n")

% Latest sneeze
[latestSneeze.time, latestSneeze.index] = max(sneezeLog.Time);
latestSneeze.date = sneezeLog.Date(latestSneeze.index);
latestSneeze.day = day(latestSneeze.date, 'name');
latestSneeze.month = month(latestSneeze.date, 'name');
fprintf("Latest Sneeze: " + string(latestSneeze.date) + " (a " + string(latestSneeze.day) + " in " + string(latestSneeze.month) + ") at " + string(latestSneeze.time) + " \n")

% Proportion of days with sneezes
sneezeRatio = nnz(sneezeTracker.Number) / height(sneezeTracker);
fprintf("Sneeze Proportion: Sneezed on " + num2str(round(100*sneezeRatio,2)) + "%% of days \n")

%%%%%%%%%%%%%%%%%%%%%%%% Streaks %%%%%%%%%%%%%%%%%%%%%%%%

% Initialise longest sneeze streak values
maxStreak = 0;
maxStreakSneezes = 0;
maxStreakStart = datetime(2025, 01, 01);

% Initialise current sneeze streak values
currentStreak = 0;
currentStreakSneezes = 0;
currentStreakStart = datetime(2025, 01, 01);

% For each day in tracker
for i = 1:height(sneezeTracker)
    % Get current date/time
    currentDate = sneezeTracker.Date(i);
    currentSneezes = sneezeTracker.Number(i);
    
    % If the day has a sneeze, increase sneeze streak / update max streak
    if currentSneezes > 0
        currentStreak = currentStreak + 1;
        currentStreakSneezes = currentStreakSneezes + currentSneezes;

        % Set as streak start, if appropriate
        if currentStreak == 1
            currentStreakStart = currentDate;
        end

        % If current streak is longest, update max streak
        if currentStreak > maxStreak
            maxStreak = currentStreak;
            maxStreakSneezes = currentStreakSneezes;
            maxStreakStart = currentStreakStart;
        end

    % If the day has no sneeze (and there has been a streak), end streak        
    else
        % Current streak is now 0
        currentStreak = 0;
        currentStreakSneezes = 0;
    end
end

% Calculate streak end (have -1 because streak is inclusive)
maxStreakEnd = maxStreakStart + (maxStreak - 1);

% Print politely
fprintf("Longest Sneeze Streak: " + num2str(maxStreak) + " days (with " + num2str(maxStreakSneezes) + " sneezes), starting on " + string(maxStreakStart) + " and ending on " + string(maxStreakEnd) + " \n")

% Initialise longest no sneeze streak values
maxNoStreak = 0;
maxNoStreakStart = datetime(2025, 01, 01);

% Initialise current no sneeze streak values
currentNoStreak = 0;
currentNoStreakStart = datetime(2025, 01, 01);

% For each day in tracker
for i = 1:height(sneezeTracker)
    % Get current date/time
    currentDate = sneezeTracker.Date(i);
    currentSneezes = sneezeTracker.Number(i);
    
    % If the day has no sneeze, increase streak / update max streak
    if currentSneezes == 0
        currentNoStreak = currentNoStreak + 1;

        % Set as streak start, if appropriate
        if currentNoStreak == 1
            currentNoStreakStart = currentDate;
        end

        % If current streak is longest, update max streak
        if currentNoStreak > maxNoStreak
            maxNoStreak = currentNoStreak;
            maxNoStreakStart = currentNoStreakStart;
        end

    % If the day has a sneeze (and there has been a streak), end streak        
    else
        % Current streak is now 0
        currentNoStreak = 0;
    end
end

% Calculate streak end (have -1 because streak is inclusive)
maxNoStreakEnd = maxNoStreakStart + (maxNoStreak - 1);

% Print politely
fprintf("Longest No Sneeze Streak: " + num2str(maxNoStreak) + " days, starting on " + string(maxNoStreakStart) + " and ending on " + string(maxNoStreakEnd) + " \n")

end
%%%%%%%%%%%%%%%%%%%%%%%% Helper Functions %%%%%%%%%%%%%%%%%%%%%%%%
% Function to create new figure of the correct size
function new_figure()
    % Update figure counter
    global numberFigures
    numberFigures = numberFigures + 1;

    % Create new figure
    figure(numberFigures); clf;

    % Set size
    set(figure(numberFigures), 'position', [10,50, 750,500])
end