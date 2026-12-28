function s = wo_run_tests()
% Tests of the planning functions. Every line of the result is a largest difference
% that has to be zero apart from rounding. Output: results/tests.json
here = fileparts(mfilename('fullpath'));  addpath(fullfile(here,'src'));
c = wo_case(fullfile(here,'cases','coast'));
o = wo_offers(c);  w = wo_wishes(c);  U = numel(w.name);
N = c.members;  M = numel(o.cost);
gap = @(a,b) max(abs(a(:) - b(:)));

% 1. first record of a plan against a search through all records with full matrices
s.choice = 0;  s.apparent = 0;
[weight,rule] = wo_rules(w.weight);
for i = 1:U+2
    q = wo_plan(o,w.Z,w,weight(i,:),rule{i},1);
    v = zeros(M,U);
    for j = 1:M
        m = o.block == j;  A = o.G(:,m) - mean(o.G(:,m),1);  D = w.Z - mean(w.Z,1);
        K = (A'*A/(N - 1) + diag(o.r(m)))\(A'*D/(N - 1));
        v(j,:) = wo_users(sum(D.^2,1)/(N - 1) - sum((A'*D/(N - 1)).*K,1),w);
    end
    t = wo_total(v,weight(i,:),rule{i});  [~,j] = min(t);
    s.choice = s.choice + (j ~= q.record);
    s.apparent = max(s.apparent,gap(v(j,:),q.left));
end

% 2. leave-one-out errors against a plan that is made again for every run left out
t = wo_share(o,w,2);  q = o;  e = zeros(N,U);
for i = 1:N
    in = [1:i-1, i+1:N];  q.G = o.G(in,:);
    a = wo_plan(q,w.Z(in,:),w,w.weight,'sum',2);
    m = ismember(o.block,a.record);
    A = q.G(:,m) - mean(q.G(:,m),1);  z = mean(w.Z(in,:),1);
    K = (A'*A/(N - 2) + diag(o.r(m)))\(A'*(w.Z(in,:) - z)/(N - 2));
    d = w.Z(i,:) - z - (o.G(i,m) - mean(q.G(:,m),1))*K;
    e(i,:) = wo_users(d.^2 + o.r(m)*K.^2,w);
end
s.left_out = gap(mean(e,1),t.checked(2,:,U+1));

% 3. price of sharing: identical users have none, and one user alone has none
v = w;  v.Z = repmat(w.Z(:,1),1,U);  v.scale = wo_scale(v.Z,v.user);
a = wo_share(o,v,2);
s.same_users = gap(wo_price(a.member,v.weight),0);

% 4. the order and the units of the data do not matter
k = N:-1:1;  q = o;  q.G = 100*o.G(k,:) + 7;  q.r = 1e4*o.r;
v = w;  v.Z = 3*w.Z(k,:) - 5;  v.scale = wo_scale(v.Z,v.user);
a = wo_share(q,v,2);
s.units = gap(a.checked,t.checked);

% 5. three wells in four structures of files: the readings must be the same
[s.formats,s.format_names] = wo_formats(here);

% 6. apparent error of every logger for every user against another program: the file
% was computed with pyEMU 1.7.0 (class Schur) from the runs of the same case
f = wo_table(fullfile(here,'data','pyemu_coast.csv'));
v = [str2double(wo_column(f,'supply')), str2double(wo_column(f,'farmers')), str2double(wo_column(f,'nature'))];
s.pyemu = 0;
D = w.Z - mean(w.Z,1);
for j = 1:M
    m = o.block == j;  A = o.G(:,m) - mean(o.G(:,m),1);
    K = (A'*A + (N - 1)*diag(o.r(m)))\(A'*D);
    s.pyemu = max(s.pyemu,gap(v(j,:),wo_users(sum(D.^2,1)/(N - 1) - sum((A'*D).*K,1)/(N - 1),w)));
end
% 7. records that cost the same but not one: nothing else may change. Records of
% different costs: every plan against one that is made for its amount of money alone
v = o;  v.cost = 2.5*o.cost;  a = wo_all_plans(o,w,2,10);  b = wo_all_plans(v,w,5,10);
s.cost_unit = max(gap(a.checked,b.checked),gap(b.money,2.5*a.money));
v.cost = 1 + mod(1:M,3);  b = wo_all_plans(v,w,4,10);
s.cost_spent = 0;  s.cost_plans = 0;
for k = 1:numel(b.money)
    q = wo_plan(v,w.Z,w,w.weight,'sum',b.money(k));
    s.cost_plans = max(s.cost_plans,gap(b.apparent(k,:,U+1),q.left(end,:)));
    for i = 1:U+3, s.cost_spent = max(s.cost_spent,sum(v.cost(b.list{i,k})) - b.money(k)); end
end

% 8. combined plan with one record for every user: each error is that of the own plan
% with one record; the same without each member
b = wo_all_plans(o,w,U);  own = zeros(1,U);
for u = 1:U, own(u) = b.apparent(1,u,u); end
s.combined = NaN;
if all(cellfun(@numel,b.use(U,:)) == 1), s.combined = gap(b.apparent(U,:,U+3),own); end
q = o;  e = zeros(N,U);
for i = 1:N
    in = [1:i-1, i+1:N];  q.G = o.G(in,:);
    a = wo_together(q,w.Z(in,:),w,U);
    e(i,:) = wo_own_error(q,w.Z(in,:),w,a.use(U,:),o.G(i,:),w.Z(i,:));
end
s.combined_left = gap(mean(e,1),b.checked(U,:,U+3));

% 9. repeated choice: the errors of one group against a calculation step by step
h = wo_repeat(o,w,1:2);  out = 1:N/10;  in = N/10+1:N;
q.G = o.G(in,:);  v = w;  v.Z = w.Z(in,:);  t = wo_all_plans(q,v,2,10);
total = squeeze(sum(t.checked(:,:,U+1:U+3),2))/U;  [~,i] = min(total(:));  each = squeeze(sum(t.member(:,:,:,U+1:U+3),3))/U;
[k,j] = ind2sub(size(total),i);  x = each - each(:,k,j);
total(squeeze(mean(x,1)) > squeeze(std(x,0,1))/sqrt(numel(in))) = Inf;       % one standard error above the best
k = find(any(isfinite(total),2),1);  [~,j] = min(total(k,:));
if j == 3, e = wo_own_error(q,v.Z,w,t.use(k,:),o.G(out,:),w.Z(out,:)); else, e = wo_try(q,v.Z,w,t.list{U+j,k},o.G(out,:),w.Z(out,:)); end
s.repeated = gap(h.shared(out,:),e);

% 10. mistakes in the tables have to stop the program with a message that names them
[s.mistakes,s.mistakes_found,s.messages] = wo_mistakes(here);
s.runs = N;
wo_save(fullfile(here,'results'),'tests',s);
end
