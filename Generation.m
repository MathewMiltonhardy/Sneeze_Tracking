%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%                             Generating Data                             %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
clc;
%%%%%%%%%%%%%%%%%%%%%%%% 2025 %%%%%%%%%%%%%%%%%%%%%%%%
Graphical_Analysis("2025")

%%%%%%%%%%%%%%%%%%%%%%%% 2026 %%%%%%%%%%%%%%%%%%%%%%%%
Graphical_Analysis("2026")

%%%%%%%%%%%%%%%%%%%%%%%% Aggregate %%%%%%%%%%%%%%%%%%%%%%%%
Graphical_Analysis("aggregate", 2026)

%TODO
%- in R, make the correlation grid thing between all combinations of
%variables to check for correlation
%- try predict severity based on other items, perhaps learn and use ordinal
%regression
% - maybe try make a probability density graph thing of WHEN sneezes might
% occur throughout the year
% - or read the textbook on behavioural psychology and see what that says,
% i.e. whether there are any fun methods to be used
