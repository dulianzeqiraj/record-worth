function p = wo_setup()
% Parameters of the coastal aquifer. Units: metres, days, cubic metres.
p.nx = 40;  p.ny = 32;  p.dx = 125;          % cells away from the shore and along it, cell size
p.dt = 7;                                    % one week
p.spin = 52;  p.rec = 52;  p.ahead = 32;     % weeks before the record, of the record, and up to early November
p.weeks = p.spin + p.rec + p.ahead;          % week 1 begins on 1 April
p.Tmed = 2500;  p.Tsd = 0.3;                 % median of the mean transmissivity and its spread (log)
p.varlnT = 0.5; p.lenT = 600;                % variance and correlation length of ln T inside the plain
p.Smed = 0.08;  p.Ssd = 0.3;                 % specific yield
p.share = 0.8;  p.sharesd = 0.2;             % share of the excess rain that reaches the water table
p.delay = 21;                                % mean delay of the recharge below the root zone, days
p.rain = [3.0 1.2];                          % mean rain and seasonal amplitude, mm/d (wettest in December)
p.rainyear = 0.15;                           % spread of the yearly rain total (log)
p.evap = [1.9 1.6];                          % evaporation demand and seasonal amplitude, mm/d (highest in July)
p.inflow = 1.0; p.inflowsd = 0.3;            % inflow from the hills per metre of width, m2/d
p.inflowseason = 0.3; p.inflownoise = 0.10;  % its season and its weekly noise (relative)
p.sea = [0.05 0.08 0.10 0.7];                % sea level: spread of the mean, season, weekly spread (m), memory
p.wellx = 12;  p.welly = [6 11 16 21 26];    % cells of the five pumping wells
p.pump = [12000 20000];                      % total pumping outside and during June to September, m3/d
p.site = [0.3 0.8 1.2 1.9 2.6 3.3 4.0 4.7];  % distance of the observation wells from the sea, km
p.siteline = 18;                             % line of cells of the observation wells
p.noise = 0.02;                              % error of a logger, m
p.seanoise = 0.01;                           % error of the tide gauge, m
p.rainnoise = 0.3;                           % error of the rain gauge, mm/d
p.field = {21:28, 22:30};                    % cells of the irrigated fields, 2.5 to 3.5 km from the sea
p.wetland = {3:6, 3:10};                     % cells of the wetland, 0.25 to 0.75 km from the sea
p.runs = 20000;                              % simulated aquifers
p.first = 20270101;                          % start number of the random numbers
end
