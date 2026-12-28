function a = wo_plan_case(folder,data,most)
% Plans the records for the users of a case, and tells what sharing costs them.
%   folder  folder of the case with its tables, for example cases/coast
%   data    folder of the readings (standard: the folder of the case)
%   most    largest total cost of a plan (standard: most_cost of the settings, or 4)
% The settings of the case may also contain
%   small          price of sharing that does not matter to the users (0.05)
%   sure           standard errors that a statement needs (3)
%   near           the cheapest network within this number of standard errors of the
%                  smallest error is advised (1)
%   forecast_year  year for which the goals are forecast with the advised network
% The tables are checked first. Results are written to the folder plan of the case:
% records.csv, errors.csv, price.csv, forecast.csv, plan.json and, in plain words,
% summary.txt. Files of an earlier run are removed at the start.
addpath(fullfile(fileparts(mfilename('fullpath')),'src'));
if nargin < 2 || isempty(data), data = folder; end
out = fullfile(folder,'plan');
if ~exist(out,'dir'), mkdir(out); end
for name = {'records.csv','errors.csv','price.csv','forecast.csv','plan.json','summary.txt'}
    if exist(fullfile(out,name{1}),'file'), delete(fullfile(out,name{1})); end
end
wo_check_files(folder,data);
c = wo_case(folder,data);
if nargin < 3, most = wo_entry(c,'most_cost',4); end
c = wo_check_wishes(c,most);
o = wo_offers(c);  w = wo_wishes(c);
s = wo_all_plans(o,w,most);
near = wo_entry(c,'near',1);  h = wo_repeat(o,w,s.money,near);
b = wo_advice(s,h,w.weight,wo_entry(c,'small',0.05),wo_entry(c,'sure',3),near);
b.user = w.name;  b.weight = w.weight;  b.members = s.members;
b.money = s.money;  b.list = s.list;  b.use = s.use;  b.apparent = s.apparent;  b.checked = s.checked;
b.repeated = struct('step',h.step,'rule',h.rule,'size',h.size,'alone',wo_mean(h.alone), ...
    'own',wo_mean(h.own),'shared',wo_mean(h.shared));
b.offers = numel(o.cost);  b.goals = accumarray(w.user(:),1,[numel(w.name) 1])';
b.dropped = [o.dropped w.dropped];
b.plan = [strcat(w.name(:)',' alone'), {'smallest sum','best for the user served worst','combined'}];
b.name = o.name;
wo_write_plan(out,b,c,o,w);
year = wo_entry(c,'forecast_year',0);
if year > 0 && b.step > 0, b.forecast = wo_write_forecast(out,b,c,o,w,year); end
wo_save(out,'plan',b);
wo_summary(out,b);
if nargout > 0, a = b; end
end
