function wo_run_fetch_france(raw)
% Wells and monthly levels of the French districts, from the public service Hub'Eau.
% Input:  data/france_stations.csv, stations that were active in 1995
% Output: cases/france/places.csv, cases/france/levels.csv
% raw is a folder for the files of the single wells (standard: work/france).
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
if nargin < 1, raw = fullfile(here,'work','france'); end
if ~exist(raw,'dir'), mkdir(raw); end
t = wo_table(fullfile(here,'data','france_stations.csv'));
code = wo_column(t,'code');  n = t.rows;
number = @(name) str2double(wo_column(t,name));
first = wo_column(t,'first');  last = wo_column(t,'last');
keep = number('readings') >= 300 & ~cellfun(@isempty,first) & ~cellfun(@isempty,last);
for i = find(keep)', keep(i) = wo_day(first(i),'yyyy-mm-dd') <= datenum(1995,12,1) && wo_day(last(i),'yyyy-mm-dd') >= datenum(2024,12,31); end
[x,y] = wo_laea(number('longitude'),number('latitude'));  x = x/1000;  y = y/1000;
d = zeros(n,1);  d(keep) = wo_circles(x(keep),y(keep),40,12);
chosen = false(n,1);
for k = 1:max(d)                                       % at most 45 wells of a district, at random
    i = find(d == k);
    [~,o] = sort(wo_uniform(numel(i),k,20270401));
    chosen(i(o(1:min(end,45)))) = true;
end
i = find(chosen);  [~,o] = sort(d(i));  i = i(o);
f = fopen(fullfile(here,'cases','france','places.csv'),'w','n','UTF-8');
fprintf(f,'place,x,y,district\n');
for j = i', fprintf(f,'%s,%.3f,%.3f,%d\n',code{j},x(j),y(j),d(j)); end
fclose(f);
f = fopen(fullfile(here,'cases','france','levels.csv'),'w','n','UTF-8');
fprintf(f,'place,month,mean,lowest,highest,readings,reconstructed\n');
for j = i'
    file = fullfile(raw,[strrep(code{j},'/','_') '.csv']);
    if ~exist(file,'file'), wo_fetch(code{j},file); end
    s = dir(file);
    if s.bytes == 0, continue, end
    q = wo_table(file,';');
    day = wo_day(wo_column(q,'date_mesure'),'yyyy-mm-dd');  v = str2double(wo_column(q,'niveau_nappe_eau'));
    good = strcmp(wo_column(q,'qualification'),'Correcte') & ~isnan(v);
    again = strncmp(wo_column(q,'mode_obtention'),'Valeur reconstit',16);
    s = datevec(day);  m = 12*s(:,1) + s(:,2) - 1;
    for a = unique(m(good))'
        g = good & m == a;
        fprintf(f,'%s,%04d-%02d,%.3f,%.3f,%.3f,%d,%d\n',code{j},floor(a/12),mod(a,12) + 1,mean(v(g)),min(v(g)),max(v(g)),sum(g),sum(g & again));
    end
end
fclose(f);
end
