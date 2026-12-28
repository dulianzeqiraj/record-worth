function m = wo_shades(name,n)
% Colour maps with n colours, from low to high values:
%   'water'  white to dark blue
%   'earth'  pale sand to dark brown
%   'heat'   white over yellow and red to dark red
%   'two'    blue over white to red, white in the middle tenth
switch name
    case 'water'
        p = [1 1 1; 0.86 0.92 0.97; 0.62 0.79 0.88; 0.26 0.57 0.78; 0.03 0.32 0.61; 0.02 0.16 0.36];
        x = 0:0.2:1;
    case 'earth'
        p = [1 0.98 0.92; 0.96 0.87 0.68; 0.86 0.68 0.42; 0.64 0.43 0.22; 0.36 0.21 0.11];
        x = 0:0.25:1;
    case 'heat'
        p = [1 1 1; 1 0.93 0.62; 0.99 0.70 0.30; 0.89 0.33 0.17; 0.62 0.03 0.15; 0.30 0 0.12];
        x = 0:0.2:1;
    case 'two'
        p = [0.02 0.19 0.38; 0.13 0.40 0.67; 0.42 0.68 0.84; 0.80 0.90 0.95; 1 1 1; ...
             1 1 1; 0.99 0.86 0.78; 0.95 0.60 0.45; 0.80 0.24 0.22; 0.40 0 0.12];
        x = [0 0.14 0.28 0.41 0.45 0.55 0.59 0.72 0.86 1];
end
m = interp1(x,p,linspace(0,1,n));
end
