function s = wo_standin_spread(w,pilot,N,draws,first)
% The second field test repeated with more random draws of N years: worth of the
% substitute well and its spread between the draws. Rows: number of wells to
% choose from. Columns: apparent, real, cross-validated with the choice repeated,
% cross-validated with the choice kept.
[A,i] = wo_autumns(w,setdiff(1:size(w.level,2),pilot));
n = numel(i);  M = [1 3 10 30 100 300 n-1];
near = wo_near(w.x(i),w.y(i),n - 1);
o = wo_standins(A,near,M,N,draws,first);
e = o.random;
s.years = N;  s.draws = draws;  s.candidates = M;
s.worth = share(mean(e,3));
v = zeros(numel(M),4,draws);
for k = 1:draws, v(:,:,k) = share(e(:,:,k)); end
s.spread = std(v,0,3);
end
function s = share(e)
s = 1 - [e(:,1)./e(:,2), e(:,3)./e(:,4), e(:,5)./e(:,7), e(:,6)./e(:,7)];
end
