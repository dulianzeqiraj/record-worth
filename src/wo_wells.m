function w = wo_wells(data,work)
% Weekly groundwater levels of the wells in Germany (data set GEMS-GER, version 5).
%   data   folder with the unpacked files (folders dynamic and static)
%   work   folder for the file wells.mat, written by the first call
%   level  level in metres (weeks by wells);   seen  true where it was observed
%   day    date of every week (Monday);        x, y  coordinates in metres
store = fullfile(work,'wells.mat');
if exist(store,'file')
    s = load(store);  w = s.w;  return
end
n = numel(dir(fullfile(data,'dynamic','MW_*.csv')));
for i = 1:n
    f = fopen(fullfile(data,'dynamic',sprintf('MW_%d.csv',i)),'r');
    head = strsplit(strtrim(fgetl(f)),',');
    if i == 1
        a = find(strcmp(head,'GWL'));  b = find(strcmp(head,'GWL_flag'));  m = numel(head);
        form = ['%s' repmat('%*f',1,a-2) '%f' repmat('%*f',1,b-a-1) '%s' repmat('%*f',1,m-b)];
    end
    t = textscan(f,form,'Delimiter',',');
    fclose(f);
    if i == 1
        k = numel(t{1});  date = t{1};
        w.level = zeros(k,n);  w.seen = false(k,n);
    elseif numel(t{1}) ~= k || ~strcmp(t{1}{1},date{1}) || ~strcmp(t{1}{end},date{end})
        error('Well %d has other weeks than the first well.',i);
    end
    w.level(:,i) = t{2};
    w.seen(:,i) = strcmpi(strtrim(t{3}),'True');
end
w.day = datenum(date,'yyyy-mm-dd');
v = datevec(w.day);
w.year = v(:,1);  w.month = v(:,2);
d = dir(fullfile(data,'static','static_features*.csv'));
f = fopen(fullfile(data,'static',d(1).name),'r');
head = strsplit(strtrim(fgetl(f)),',');
w.x = nan(1,n);  w.y = w.x;
line = fgetl(f);
while ischar(line)
    v = regexp(line,',(?=(?:[^"]*"[^"]*")*[^"]*$)','split');      % a comma inside quotes does not separate
    i = str2double(strrep(v{strcmp(head,'MW_ID')},'MW_',''));
    w.x(i) = str2double(v{strncmp(head,'Easting',7)});
    w.y(i) = str2double(v{strncmp(head,'Northing',8)});
    line = fgetl(f);
end
fclose(f);
save('-v7',store,'w');
end
