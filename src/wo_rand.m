function [u,s] = wo_rand(s)
% Uniform random numbers, one per column of the state s (6 x n).
% Combined multiple recursive generator of L'Ecuyer (1999), written out so
% that every program version returns the same numbers.
m1 = 4294967087;  m2 = 4294944443;
a = mod(1403580*s(2,:) - 810728*s(1,:), m1);
b = mod(527612*s(6,:) - 1370589*s(4,:), m2);
s = [s(2,:); s(3,:); a; s(5,:); s(6,:); b];
u = mod(a - b, m1);
u(u==0) = m1;
u = u/(m1 + 1);
end
