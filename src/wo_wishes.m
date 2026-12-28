function w = wo_wishes(c)
% What the users want to know, from the table goals.csv. Columns:
%   user, place, variable
%   from, to    months from the date of the forecast, for example 0 and 6
%   what        mean, min or max of this time
%   weight      weight of the user in a shared plan (standard 1)
%   limit       level that matters to the user (may be empty)
% A goal may lack one value in ten; the gaps are marked with NaN.
% Results: Z members by goals, user the number of the user of every goal, name
% and weight of every user, scale the weight of every goal: the errors of a user
% are the mean over the goals, each as a share of the variance of the goal.
t = c.goals;
user = wo_column(t,'user');  place = wo_column(t,'place');  variable = wo_column(t,'variable');
measure = wo_column(t,'what');  weight = str2double(wo_column(t,'weight','1'));  limit = wo_column(t,'limit','');
from = str2double(wo_column(t,'from'));  to = str2double(wo_column(t,'to'));
[w.name,first] = unique(user,'first');  [~,o] = sort(first);  w.name = w.name(o);
w.weight = zeros(1,numel(w.name));  Z = {};  w.user = [];  w.place = [];  w.limit = [];  w.row = [];  w.dropped = 0;
for i = 1:t.rows
    u = find(strcmp(w.name,user{i}));  w.weight(u) = weight(i);
    j = find(strcmp(c.variable,variable{i}));
    for k = wo_select(c.places,place{i})
        z = wo_window(c,k,j,from(i),to(i),measure{i});
        if mean(isnan(z)) > 0.1 || std(z(~isnan(z))) == 0, w.dropped = w.dropped + 1;  continue, end
        Z{end+1} = z; %#ok<AGROW>
        w.user(end+1) = u;  w.place(end+1) = k;  w.row(end+1) = i;
        x = str2double(limit{i});
        if isnan(x) && ~isempty(limit{i}), v = str2double(wo_column(c.places,limit{i}));  x = v(k); end
        w.limit(end+1) = x;
    end
end
w.Z = cat(2,Z{:});  w.weight = w.weight/sum(w.weight);
for u = 1:numel(w.name)
    if ~any(w.user == u), error('No goal of the user %s has enough readings.',w.name{u}); end
end
w.scale = wo_scale(w.Z,w.user);
end
