function wo_field(w,pilot,results,task)
% The two field tests on the wells that are not in the list pilot. Every task
% writes one file into the folder results:
%   1 to 6    first test with 50, 100, 200, 400, 800 and 1600 members
%   7 and 8   the same with 100 members and an instrument error of 0.02 and 0.10
%   9         first test within every single year, 100 members
%   10 to 12  second test with 10, 15 and 20 years
wells = setdiff(1:size(w.level,2),pilot);
if task <= 9
    c = wo_cases(w,wells,2001:2022);
    N = [50 100 200 400 800 1600 100 100];
    sd = [0.05*ones(1,6) 0.02 0.10];
    draws = [1000 1000 1000 500 200 200 1000 1000];
    len = [1 4 13 26 52 -52];
end
if task <= 8
    o = wo_records(c,N(task),draws(task),len,sd(task),1000*task);
    s.members = N(task);  s.draws = draws(task);  s.error = sd(task);  s.weeks = len;
    s.wells = numel(unique(c.well));  s.cases = numel(c.goal);
    for j = 1:numel(len)
        a = o.as_is(:,:,j);  b = o.chosen(:,:,j);
        [s.worth(j,:),s.spread(j,:)] = wo_worth(a);
        s.mse(j,:) = mean(a,1);
        s.chosen(j,:) = [1 - mean(b(:,1))/mean(a(:,4)), 1 - mean(b(:,2))/mean(a(:,8)), 1 - mean(b(:,3))/mean(a(:,2)), median(b(:,4))];
        s.chosen_spread(j,:) = std([1 - b(:,1)./a(:,4), 1 - b(:,2)./a(:,8)],0,1);
        s.negative(j,:) = [mean(a(:,3) > a(:,4)), mean(b(:,1) > a(:,4))];
    end
    name = sprintf('field_records_%d',task);
elseif task == 9
    y = 2001:2022;
    for k = 1:numel(y)
        i = c.year == y(k);
        d.record = c.record(i,:);  d.goal = c.goal(i);  d.well = c.well(i);  d.year = c.year(i);
        o = wo_records(d,100,100,[1 52],0.05,20000 + 100*k);
        s.year(k) = y(k);  s.cases(k) = sum(i);
        s.last(k,:) = wo_worth(o.as_is(:,:,1));
        s.long(k,:) = wo_worth(o.as_is(:,:,2));
        s.chosen(k) = 1 - mean(o.chosen(:,1,2))/mean(o.as_is(:,4,2));
    end
    name = 'field_years';
else
    N = [10 15 20];  N = N(task - 9);
    [A,i] = wo_autumns(w,wells);
    n = numel(i);  M = [1 3 10 30 100 300 n-1];
    near = wo_near(w.x(i),w.y(i),n - 1);
    o = wo_standins(A,near,M,N,20,30000 + 100*task);
    s.years = N;  s.wells = n;  s.candidates = M;
    s.random = share(mean(o.random,3));
    s.first = share(o.first);
    d = sqrt((w.x(i(near(1,:))) - w.x(i)).^2 + (w.y(i(near(1,:))) - w.y(i)).^2)/1000;
    s.nearest_km = median(d);
    d = sqrt((w.x(i(near(10,:))) - w.x(i)).^2 + (w.y(i(near(10,:))) - w.y(i)).^2)/1000;
    s.tenth_km = median(d);
    name = sprintf('field_standin_%d',N);
end
wo_save(results,name,s);
end
function s = share(e)
% Worth: claimed, real, left out with the choice repeated, left out with the choice kept.
s = 1 - [e(:,1)./e(:,2), e(:,3)./e(:,4), e(:,5)./e(:,7), e(:,6)./e(:,7)];
end
