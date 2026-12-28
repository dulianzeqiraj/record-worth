function o = wo_near(x,y,m)
% The m nearest other wells of every well (m by wells), the nearest first.
n = numel(x);
o = zeros(m,n);
for k = 1:n
    d = (x - x(k)).^2 + (y - y(k)).^2;
    d(k) = -1;                               % the well itself comes first and is left out
    [~,q] = sort(d);
    o(:,k) = q(2:m+1);
end
end
