function s = wo_example_wells(w,wells)
% Substitute wells: how far away the chosen well lies, and a typical case for
% Figure 1. The case is the well with the median real worth when its substitute is
% chosen among all other wells with the first ten years.
[A,i] = wo_autumns(w,wells);
n = numel(i);  M = [1 3 10 30 100 300 n-1];
near = wo_near(w.x(i),w.y(i),n - 1);
u = wo_uniform(size(A,1),31000 + (1:20),20261226);          % ten years drawn at random as in the second test
x = w.x(i);  y = w.y(i);
km = zeros(numel(M),20);
for a = 1:20
    [~,k] = sort(u(:,a));
    j = wo_best(A(sort(k(1:10)),:),near,M);
    for b = 1:numel(M)
        km(b,a) = median(sqrt((x(j(b,:)) - x).^2 + (y(j(b,:)) - y).^2))/1000;
    end
end
s.candidates = M;  s.distance_km = mean(km,2)';
learn = 1:10;  later = 11:size(A,1);
[j,r] = wo_best(A(learn,:),near,M(end));
P = A(learn,j);  Q = A(learn,:);
b = sum((P - mean(P,1)).*(Q - mean(Q,1)),1)./sum((P - mean(P,1)).^2,1);
e = A(later,:) - mean(Q,1) - b.*(A(later,j) - mean(P,1));
tried = 1 - mean(e.^2,1)./mean((A(later,:) - mean(Q,1)).^2,1);
s.median_claimed = median(r.^2);  s.median_real = median(tried);
s.negative = mean(tried < 0);
[~,o] = sort(tried);  k = o(round(n/2));
s.well = i(k);  s.stand_in = i(j(k));  s.claimed = r(k)^2;  s.real = tried(k);  s.slope = b(k);
s.distance = sqrt((x(j(k)) - x(k))^2 + (y(j(k)) - y(k))^2)/1000;
s.years = 1991:2022;
for t = 1:numel(s.years)
    a = wo_autumn(w,[s.well s.stand_in],s.years(t));
    s.level(t,:) = a;
end
s.x = x([k j(k)]);  s.y = y([k j(k)]);
s.edges = -1:0.1:1;                                         % worth of all wells, in classes
c = r.^2;  v = max(tried,-0.999);
for a = 1:numel(s.edges)-1
    s.claimed_count(a) = sum(c > s.edges(a) & c <= s.edges(a+1));
    s.real_count(a) = sum(v > s.edges(a) & v <= s.edges(a+1));
end
s.below = sum(tried <= -1);                                  % they are counted in the first class
s.wells = n;

% The weekly levels of the first well around the record and the goal of 2015,
% in standard units of the weeks before the record.
last = find(w.day < datenum(2015,4,1),1,'last');
week = last-51:last;  past = 1:last-52;
q = w.level(past(w.seen(past,s.well)),s.well);
show = last-103:last+39;
s.record_day = w.day(show)' - datenum(2015,4,1);
s.record_level = (w.level(show,s.well)' - mean(q))/std(q);
s.record_seen = double(w.seen(show,s.well))';
s.record_weeks = [numel(show)-39-51 numel(show)-39];        % first and last week of the record among the weeks shown
s.record_ok = all(w.seen(week,s.well));
end
