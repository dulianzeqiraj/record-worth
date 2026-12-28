function [x,y] = wo_laea(longitude,latitude)
% Equal-area projection of the European grid (EPSG:3035: centre 10 degrees east and
% 52 degrees north, ellipsoid GRS80), in metres, the grid of the well coordinates.
a = 6378137;  f = 1/298.257222101;  e2 = f*(2 - f);  e = sqrt(e2);
r = pi/180;  b0 = 52*r;  l = (longitude - 10)*r;  b = latitude*r;
q = @(s) (1 - e2)*(s./(1 - e2*s.^2) - log((1 - e*s)./(1 + e*s))/(2*e));
qp = q(1);  s = asin(q(sin(b))/qp);  s0 = asin(q(sin(b0))/qp);
R = a*sqrt(qp/2);
D = a*cos(b0)/(sqrt(1 - e2*sin(b0)^2)*R*cos(s0));
B = R*sqrt(2./(1 + sin(s0)*sin(s) + cos(s0)*cos(s).*cos(l)));
x = 4321000 + B*D.*cos(s).*sin(l);
y = 3210000 + B/D.*(cos(s0)*sin(s) - sin(s0)*cos(s).*cos(l));
end
