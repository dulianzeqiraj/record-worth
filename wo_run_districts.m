function wo_run_districts(country)
% Do several users need plans of their own, or only seem to? Test with measured
% levels, for country germany (first look) or france (rules fixed before, see
% notes/shared_test_plan.md). A district is a circle of 40 km radius; its wells are
% dealt to three users in turn. Every draw takes N years at random for the plans.
%   near  the three users of the same district share a plan
%   far   the three users live in three districts, at least 150 km apart
% loss is what a district's users lose by sharing (apparent, real, checked), middle
% its mean, standard error, median and interval, in the fourth row for apparent - real.
% Output: results/districts_<country>.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
if strcmp(country,'germany'), data = wo_data(here); else, data = fullfile(here,'cases',country); end
c = wo_case(fullfile(here,'cases',country),data);
r = wo_offers(c);  g = wo_wishes(c);  U = numel(g.name);
x = str2double(wo_column(c.places,'x'));  y = str2double(wo_column(c.places,'y'));
if max(x) > 1e5, x = x/1000;  y = y/1000; end                  % kilometres
use = find(ismember(1:numel(x),r.place) & accumarray(g.place(:),1,[numel(x) 1])' == U);
d = wo_circles(x(use),y(use),40,9);  n = max(d);
wells = cell(1,n);  user = cell(1,n);  cx = zeros(1,n);  cy = cx;
for i = 1:n
    k = use(d == i);
    [~,o] = sort(wo_uniform(numel(k),i,20270402));
    wells{i} = k(o(1:min(end,36)));  user{i} = mod(0:numel(wells{i})-1,U) + 1;
    cx(i) = mean(x(k));  cy(i) = mean(y(k));
end
s.country = country;  s.years = c.members;  s.usable = numel(use);  s.size = cellfun(@numel,wells);
s.x = cx;  s.y = cy;  s.members = [12 16 20];  s.draws = 20;  s.arm = {'near','far'};
s.again = zeros(n,3);
for i = 1:n
    [o,w] = wo_part(r,g,wells{i},user{i});
    s.again(i,:) = wo_again(o,w,40,1000*i + (1:40),20270403);
end
again = wo_uniform(n,1:2000,20270405);                 % districts drawn with replacement
s.again_more = wo_middle(s.again(:,2) - s.again(:,1),again);
steps = 3;  far = cell(1,s.draws);
for draw = 1:s.draws, far{draw} = wo_triples(cx,cy,150,wo_uniform(n,draw,20270406)); end
for q = 1:numel(s.members)
    N = s.members(q);
    % sums over the draws for every district: steps, shared plans, apparent-real-checked
    loss = zeros(n,steps,2,3,2);  times = zeros(n,2);  own = zeros(n,steps,3,2);  before = zeros(n,3,2);
    t = cell(1,2);  t{1} = zeros(0,steps,2);  t{2} = t{1};
    for draw = 1:s.draws
        for arm = 1:2
            if arm == 1, m = n; else, m = size(far{draw},1); end
            for i = 1:m
                if arm == 1, home = [i i i]; else, home = far{draw}(i,:); end
                k = [];  owner = [];
                for u = 1:U
                    a = wells{home(u)}(user{home(u)} == u);
                    k = [k a];  owner = [owner u*ones(1,numel(a))]; %#ok<AGROW>
                end
                [o,w] = wo_part(r,g,k,owner);
                e = wo_district(o,w,N,1,steps,((arm-1)*n + i - 1)*s.draws + draw,20270404);
                for u = 1:U                                % what the user loses by sharing
                    h = home(u);  z = cat(4,e.apparent,e.real,e.checked);
                    v = z(:,u,U+1:end,:) - z(:,u,u,:);
                    loss(h,:,:,:,arm) = loss(h,:,:,:,arm) + reshape(v,[1 steps 2 3]);
                    own(h,:,:,arm) = own(h,:,:,arm) + reshape(z(:,u,u,:),[1 steps 3]);
                    before(h,:,arm) = before(h,:,arm) + e.before(:,u)';
                    times(h,arm) = times(h,arm) + 1;
                end
                t{arm}(end+1,:,:) = e.price(:,:,1,3)./e.doubt(:,:,1);
            end
        end
    end
    for arm = 1:2
        a = times(:,arm);
        b(arm).loss = loss(:,:,:,:,arm)./a;  b(arm).own = own(:,:,:,arm)./a;
        b(arm).before = before(:,:,arm)./a;  b(arm).times = a;
        b(arm).statistic = t{arm};  b(arm).middle = zeros(steps,2,4,5);
        for k = 1:steps
            for j = 1:2
                v = b(arm).loss(:,k,j,:);
                for e = 1:3, b(arm).middle(k,j,e,:) = wo_middle(v(:,:,:,e),again); end
                b(arm).middle(k,j,4,:) = wo_middle(v(:,:,:,1) - v(:,:,:,2),again);
            end
        end
    end
    s.result(q).arm = b;
    fprintf('%s, %d years: %d districts, %d draws\n',country,N,n,s.draws);
end
wo_save(fullfile(here,'results'),['districts_' country],s);
end
