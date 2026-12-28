function s = wo_spread(c,len,sd)
% Second moments over all cases (every well counts once, its years share the weight).
% For a record of len weeks and an instrument error sd:
%   d        independent values,   worth  of the record with an infinite ensemble
%   ratio    t of these cases over t of a normal distribution with the same covariance
%   part     share of the variance of the record in its first, second and third component
%   size_error   correlation between the size of the record and the square of the error
[~,~,g] = unique(c.well);
n = accumarray(g,1);  a = 1./n(g);  a = a/sum(a);           % weights of the cases
s.weeks = len;  s.error = sd;
z = c.goal - a'*c.goal;  s2 = a'*z.^2;
for i = 1:numel(len)
    G = c.record(:,end-len(i)+1:end);  G = G - a'*G;
    C = G'*(a.*G);  b = G'*(a.*z);
    v = sort(eig(C),'descend');  v = v/sum(v);  v(end+1:3) = 0;
    s.part(i,:) = v(1:3);
    for j = 1:numel(sd)
        r = sd(j)^2;  S = C + r*eye(len(i));
        k = S\b;  left = s2 - b'*k;
        s.d(i,j) = trace(S\C);  s.worth(i,j) = 1 - left/s2;
        m = left - r*(k'*k);                                % variance of the rest without noise
        q = r*k;
        e = z - G*k;                                        % the rest in every case
        h = sum((G/S).*G,2);                                % size of the record
        t = a'*(e.^2.*h) - q'*(S\q);
        s.t(i,j) = t;  s.t_normal(i,j) = s.d(i,j)*m + q'*(S\q);
        s.ratio(i,j) = t/s.t_normal(i,j);
        x = h - a'*h;  y = e.^2 - a'*e.^2;
        s.size_error(i,j) = (a'*(x.*y))/sqrt((a'*x.^2)*(a'*y.^2));
        s.kurtosis(i,j) = (a'*e.^4)/(a'*e.^2)^2;
    end
end
s.variance = s2;
% The record of 52 weeks with an instrument error of 0.05: size of the record
% over its mean (quantiles 5, 25, 50, 75 and 95 per cent of the cases), its limits
% of 5 and 95 per cent for a normal distribution (from a chi-square distribution
% with the same mean and variance), and the worth for N members after the function
% wo_law with the covariance of all cases.
G = c.record - a'*c.record;  C = G'*(a.*G);  b = G'*(a.*z);
r = 0.05^2;
h = sum((G/(C + r*eye(52))).*G,2);  h = h/(a'*h);
[h,o] = sort(h);  p = cumsum(a(o));
q = [0.05 0.25 0.5 0.75 0.95];
for i = 1:5, s.size(i) = h(find(p >= q(i),1)); end
v = eig(C);  v = v./(v + r);  n = sum(v)^2/sum(v.^2);
s.size_normal = 2*gammaincinv([0.05 0.95],n/2)/n;
s.law_members = [50 100 200 400 800 1600];
for i = 1:6
    N = s.law_members(i);  x = wo_law(C,b,s2,r*ones(1,52),N);
    s.law(i,:) = 1 - [x.claimed/s2, x.real/((1 + 1/N)*s2)];
end
end
