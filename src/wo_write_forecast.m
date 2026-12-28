function s = wo_write_forecast(out,a,c,o,w,year)
% Forecast of every goal in one year with the readings of the advised plan. The
% year may be new: only the planned records need readings. Table forecast.csv.
U = numel(w.name);
use = repmat(a.list(U + a.rule,a.step),1,U);                     % records that every user reads
if a.rule == 3, use = a.use(a.step,:); end
[G,absent] = wo_now(c,o,a.list{U + a.rule,a.step},year);
s.year = year;  s.without_readings = o.name(absent);
M = numel(w.user);  s.middle = nan(1,M);  s.spread = nan(1,M);  s.chance = nan(1,M);
for u = 1:U
    record = use{u}(~ismember(use{u},absent));  i = w.user == u;
    if isempty(record), warning('No planned record of the user %s has readings in %d.',w.name{u},year);  continue, end
    [m,d] = wo_forecast(o,w,record,G);
    s.middle(i) = m(i);  s.spread(i) = d(i);
end
i = ~isnan(w.limit) & ~isnan(s.middle);
s.chance(i) = 0.5*erfc((s.middle(i) - w.limit(i))./s.spread(i)/sqrt(2));
f = fopen(fullfile(out,'forecast.csv'),'w','n','UTF-8');
fprintf(f,'user,place,year,forecast,standard deviation,limit,chance to be below the limit\n');
for i = find(~isnan(s.middle))
    fprintf(f,'"%s","%s",%d,%.3f,%.3f,',w.name{w.user(i)},c.place{w.place(i)},year,s.middle(i),s.spread(i));
    if isnan(w.limit(i)), fprintf(f,',\n'); else, fprintf(f,'%.3f,%.3f\n',w.limit(i),s.chance(i)); end
end
fclose(f);
end
