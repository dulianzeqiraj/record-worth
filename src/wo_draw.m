function [w,g] = wo_draw(p,runs)
% Weather and ground of the given runs. A run depends on its own number only.
n = p.nx*p.ny;
m = 4*p.weeks + 12;                          % random numbers of the weather
u = wo_uniform(m + n + 2,runs,p.first);
w = wo_weather(p,u(1:m,:));
g = wo_ground(p,-sqrt(2)*erfcinv(2*u(m + (1:n+2),:)));
end
