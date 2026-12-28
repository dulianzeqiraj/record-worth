function wo_run_ried()
% Four users of the groundwater in the Hessian Ried: the network from all years, and
% what networks made every year from 2007 on, with the years before, would have given.
% The shared plan with the smallest sum is also made with other weights of the users.
% It needs the weekly levels of the data set GEMS-GER (see README.md).
% Output: results/ried.json and the tables in cases/ried/plan
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
folder = fullfile(here,'cases','ried');
p = wo_plan_case(folder,wo_data(here));
c = wo_case(folder,wo_data(here));
o = wo_offers(c);  w = wo_wishes(c);  s.weights = wo_weights(o,w,p.step);
h = wo_repeat(o,w,1:c.most_cost,0);                      % the other rule: network with the smallest error
[a,b] = wo_mean((h.shared - h.own)*w.weight');
s.smallest = struct('gain',1 - wo_mean(h.shared)./wo_mean(h.alone),'all',[a b],'step',h.step);
c.last_year = c.forecast_year;
c.year = (c.first_year:c.last_year)';  c.members = numel(c.year);
o = wo_offers(c);  w = wo_wishes(c);  U = numel(w.name);
s.user = w.name;  s.goals = accumarray(w.user(:),1,[U 1])';  s.offers = numel(o.cost);  s.years = c.year;
s.x = str2double(wo_column(c.places,'x'))/1000;  s.y = str2double(wo_column(c.places,'y'))/1000;
s.goal_user = w.user;  s.goal_place = w.place;  s.record_place = o.place;  s.place = c.place;
s.number = wo_column(c.places,'number');
h = wo_years(o,w,16,c.most_cost);  K = size(h.error,2);
s.forecast_years = c.year(h.year);  s.step = h.step;  s.rule = h.rule;  s.size = h.size;
s.none = wo_mean(h.alone);
for k = 1:K
    e = reshape(h.error(:,k,:,:),[],U,U+3);
    for p = 1:U+3, s.error(k,:,p) = wo_mean(e(:,:,p)); end
    a = zeros(size(h.alone));
    for u = 1:U, a(:,u) = e(:,u,u); end
    s.own_all(:,k) = a*w.weight';                       % mean of the users for every year
    for j = 1:3, s.shared_all(:,k,j) = e(:,:,U+j)*w.weight'; end
end
s.smallest.years = wo_mean(h.smallest);  s.advised = wo_mean(h.advised);  s.own = wo_mean(h.own);
[s.loss,s.unsure] = wo_mean(h.advised - h.own);
[s.paid,s.paid_unsure] = wo_mean((h.advised - h.own)*w.weight');
[s.saved,s.saved_unsure] = wo_mean((h.alone - h.advised)*w.weight');
% the limits of the waterworks: chance from the forecast, frequency of the past years, never
z = (h.real - h.mid)./h.spread;
s.within = mean(abs(z(~isnan(z))) < 1.645);
i = find(~isnan(w.limit));
chance = 0.5*erfc((h.mid(:,i) - w.limit(i))./h.spread(:,i)/sqrt(2));
below = double(h.real(:,i) < w.limit(i));  past = zeros(size(below));
for q = 1:size(below,1), past(q,:) = mean(w.Z(1:h.year(q)-1,i) < w.limit(i),1); end
s.brier = [mean((chance(:) - below(:)).^2), mean((past(:) - below(:)).^2), mean(below(:))];
s.below = [sum(below(:)) numel(below)];
s.seen = h.seen;  s.price = h.price;  s.doubt = h.doubt;
wo_save(fullfile(here,'results'),'ried',s);
end
