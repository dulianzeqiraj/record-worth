function s = wo_district(o,w,N,draws,most,stream,first)
% Plans for several users, tried on years that were not used for them. In every
% draw N years are the members; all other years are new cases.
%   o, w     records and goals (wo_offers, wo_wishes);  most  number of records
%   stream   numbers of the streams of random numbers, one for each draw
% Results (plans as in wo_share):
%   apparent, real, checked   errors, steps by users by plans, means of the draws
%   before    errors without a record: apparent, real, checked (3 by users)
%   price     price of sharing: steps by shared plans by draws by apparent, real
%             and checked;   doubt  standard error of the checked price
%   first     first record of every plan (plans by draws)
Y = size(w.Z,1);  U = numel(w.name);
pick = wo_sample(Y,N,stream,first);
q = o;  v = w;
s.apparent = zeros(most,U,U+2);  s.real = s.apparent;  s.checked = s.apparent;
s.before = zeros(3,U);  s.first = zeros(U+2,draws);
s.price = zeros(most,2,draws,3);  s.doubt = zeros(most,2,draws);
for i = 1:draws
    in = false(Y,1);  in(pick(:,i)) = true;
    q.G = o.G(in,:);  v.Z = w.Z(in,:);
    t = wo_share(q,v,most);
    new = w.Z(~in,:);  [mid,D] = wo_middle_of(v.Z);
    tried = zeros(sum(~in),most,U,U+2);
    for j = 1:U+2
        for k = 1:most, tried(:,k,:,j) = wo_try(q,v.Z,v,t.record(j,1:k),o.G(~in,:),new); end
    end
    s.price(:,:,i,1) = wo_price(reshape(t.apparent,[1 most U U+2]),w.weight);
    s.price(:,:,i,2) = wo_price(tried,w.weight);
    [s.price(:,:,i,3),s.doubt(:,:,i)] = wo_price(t.member,w.weight);
    s.apparent = s.apparent + t.apparent/draws;  s.checked = s.checked + t.checked/draws;
    s.real = s.real + reshape(wo_mean(reshape(tried,size(tried,1),[])),most,U,U+2)/draws;
    s.before = s.before + [wo_users(sum(D.^2,1)/(N - 1),w); wo_mean(wo_users((new - mid).^2,w)); wo_mean(t.alone)]/draws;
    s.first(:,i) = t.record(:,1);
end
s.draws = draws;  s.members = N;  s.user = w.name;
end
