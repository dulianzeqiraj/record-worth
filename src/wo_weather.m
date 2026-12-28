function w = wo_weather(p,u)
% Weekly forcing of a block of runs from uniform random numbers.
%   rain      rain, mm/d            (weeks by runs)
%   recharge  recharge, m/d
%   inflow    inflow from the hills, m2/d
%   sea       sea level, m
%   pump      total pumping, m3/d   (weeks)
n = p.weeks;  m = size(u,2);
z = -sqrt(2)*erfcinv(2*u);
day = ((1:n)' - 0.5)*p.dt;                              % days since 1 April
wave = @(d) cos(2*pi*(day - d)/365.25);
year = ceil((1:n)'/52);
a = 0;
factor = exp(p.rainyear*z(a + year,:) - p.rainyear^2/2);  a = a + max(year);
g = -(log(u(a + (1:n),:)) + log(u(a + n + (1:n),:)))/2;   a = a + 2*n;
w.rain = max(p.rain(1) + p.rain(2)*wave(259),0)*ones(1,m).*factor.*g;
excess = max(w.rain - (p.evap(1) + p.evap(2)*wave(106))*ones(1,m),0);
share = min(p.share*exp(p.sharesd*z(a + 1,:)),1);  a = a + 1;
w.share = share;
r = zeros(n,m);  s = mean(excess(1:52,:));  f = exp(-p.dt/p.delay);
for i = 1:n
    s = f*s + (1 - f)*excess(i,:);
    r(i,:) = s.*share/1000;
end
w.recharge = r;
q = p.inflow*exp(p.inflowsd*z(a + 1,:));  a = a + 1;
w.inflow = max(ones(n,1)*q.*(1 + p.inflowseason*wave(320)*ones(1,m) + p.inflownoise*z(a + (1:n),:)),0);  a = a + n;
s = z(a + 1,:);  x = zeros(n,m);
for i = 1:n
    s = p.sea(4)*s + sqrt(1 - p.sea(4)^2)*z(a + 1 + i,:);
    x(i,:) = p.sea(3)*s;
end
a = a + 1 + n;
w.sea = x + p.sea(2)*wave(220)*ones(1,m) + p.sea(1)*ones(n,1)*z(a + 1,:);
d = mod(day,365.25);
w.pump = p.pump(1) + (p.pump(2) - p.pump(1))*(d > 61 & d < 183);
end
