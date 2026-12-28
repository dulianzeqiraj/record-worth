function m = wo_moments(p,work)
% Mean and covariance of the monthly levels of all cells (12 values for each of
% 320 cells) and of the goal over all runs. Kept in the file moments.mat.
file = fullfile(work,'moments.mat');
if exist(file,'file')
    s = load(file);  m = s.m;  return
end
d = wo_load(p,work);
z = d.goal;  m.zm = mean(z);  m.s2 = var(z);
G = reshape(d.map,p.runs,[]);  clear d
m.gm = mean(double(G),1);
n = size(G,2);  m.C = zeros(n);  m.c = zeros(n,1);
for i = 1:500:p.runs
    k = i:i+499;
    A = double(G(k,:)) - m.gm;
    m.C = m.C + A'*A;  m.c = m.c + A'*(z(k) - m.zm);
end
m.C = m.C/(p.runs - 1);  m.c = m.c/(p.runs - 1);
save('-v7',file,'m');
end
