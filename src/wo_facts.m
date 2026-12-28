function [m,map,Z] = wo_facts(p,work)
% All runs of the simulated aquifer for three users. map: monthly levels of all
% cells (runs by 12*320, single precision). Z: goals of the water supply, the
% farmers and the nature agency. m: means, variances and covariances of all runs.
n = p.nx*p.ny/4;
map = zeros(p.runs,12*n,'single');  Z = zeros(p.runs,3);
for i = 1:p.runs/500
    s = load(fullfile(work,sprintf('block_%02d.mat',i)));
    map(s.b.runs,:) = reshape(permute(s.b.map,[3 1 2]),500,[]);
    u = load(fullfile(work,sprintf('users_%02d.mat',i)));
    Z(s.b.runs,:) = [u.b.supply(:), u.b.farmers(:), u.b.nature(:)];
end
file = fullfile(work,'facts.mat');
if exist(file,'file')
    s = load(file);  m = s.m;  return
end
m.zm = mean(Z,1);  m.s2 = var(Z,0,1);  m.gm = mean(double(map),1);
m.C = zeros(12*n);  m.c = zeros(12*n,3);
for i = 1:500:p.runs
    k = i:i+499;
    A = double(map(k,:)) - m.gm;
    m.C = m.C + A'*A;  m.c = m.c + A'*(Z(k,:) - m.zm);
end
m.C = m.C/(p.runs - 1);  m.c = m.c/(p.runs - 1);
save('-v7',file,'m');
end
