function x = wo_values(c,k,j,from,to,step)
% Values of one record for every member (members by values): variable j at place k
% between two times, as one mean (step all) or as one mean for each month (month).
if strcmp(step,'month'), a = from:to-1;  b = a + 1; else, a = from;  b = to; end
x = zeros(c.members,numel(a));
for q = 1:numel(a), x(:,q) = wo_window(c,k,j,a(q),b(q),'mean'); end
end
