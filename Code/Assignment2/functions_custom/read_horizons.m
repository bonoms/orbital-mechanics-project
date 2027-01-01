function ephemerisTable = read_horizons(filename)
%read_horizons Parse a JPL HORIZONS CSV-style ephemeris text file into a table
%
% PROTOTYPE:
%   ephemerisTable = read_horizons(filename)
%
% INPUT:
%   filename[1]            Path or name of the HORIZONS ephemeris file [char/string]
%
% OUTPUT:
%   ephemerisTable[table]  Parsed ephemeris columns with added fields:
%     .Datetime[Nx1]         Parsed calendar epoch [datetime]
%     .mjd2000[Nx1]          Epoch in Modified Julian Date 2000 [days]
%
% CONTRIBUTORS:
%   Mikhail Kalashnikov
%
% VERSIONS
%   2027-01-01: Formatted header to match assignment specification
%
    % 1. Read all lines and find $$SOE and $$EOE
    lines = readlines(filename);
    soeIdx = find(startsWith(strtrim(lines), '$$SOE'), 1);
    eoeIdx = find(startsWith(strtrim(lines), '$$EOE'), 1);

    % 2. Extract and clean column headers (2 lines above $$SOE)
    rawHeaders = strtrim(split(lines(soeIdx - 2), ','));
    rawHeaders(rawHeaders == "") = []; % Remove empty element from trailing comma
    colNames = matlab.lang.makeValidName(rawHeaders);

    % 3. Extract the data block and split by comma in memory
    dataLines = strtrim(lines(soeIdx + 1 : eoeIdx - 1));
    dataLines(dataLines == "") = []; % Drop any blank lines
    splitData = split(dataLines, ',');
    
    % Keep only the columns matching the headers (drops trailing comma column)
    splitData = splitData(:, 1:length(colNames));

    % 4. Build the table cleanly
    ephemerisTable = table();
    for k = 1:length(colNames)
        if k == 2
            % Column 2 is Calendar Date (TDB)
            ephemerisTable.(colNames{k}) = strtrim(splitData(:, k));
        else
            % All other columns are numeric
            ephemerisTable.(colNames{k}) = str2double(splitData(:, k));
        end
    end

    % 5. Convert Calendar Date string to MATLAB datetime
    cleanDateStr = erase(ephemerisTable{:, 2}, 'A.D. ');
    ephemerisTable.Datetime = datetime(cleanDateStr, 'InputFormat', 'yyyy-MMM-dd HH:mm:ss.SSSS', 'Locale', 'en_US');
    dtVec = datevec(ephemerisTable.Datetime);
    ephemerisTable.mjd2000 = arrayfun(@(i) date2mjd2000(dtVec(i, :)), 1:size(dtVec, 1)).';
end
