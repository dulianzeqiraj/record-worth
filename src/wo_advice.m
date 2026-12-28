function a = wo_advice(s,h,weight,small,sure,near)
% What the errors of the plans tell the users.
%   s       result of wo_all_plans;   h   result of wo_repeat;   weight  of every user
%   small   price of sharing that does not matter to the users (standard 0.05)
%   sure    number of standard errors that a statement needs (standard 3)
%   near    number of standard errors for the choice, see wo_best_step (standard 1)
% Results, by amounts of money by shared plans (smallest sum, best for the user served
% worst, combined):
%   seen, price, doubt    apparent price, cross-validated price and its standard error
%   verdict               1 sharing costs something, -1 it costs less than small, 0 open
%   total, largest        weighted sum of the errors and error of the user served worst
% own, none               sum of the errors with own plans and without any record
% choice, choice_doubt    smallest sum minus combined plan for the same money, and its error
% and for the plan that is advised, from the test with a repeated choice:
%   step, rule            amount of money and kind of the shared plan
%   own_step              amount of money of the best own plan of every user (0: no record)
%   gain                  share of the error that the plan removes for every user
%   loss, unsure          loss of every user against the best own plan, standard error
%   loses                 1 the user loses, -1 loses less than small, 0 open
%   cost_of_all, cost_doubt, cost_verdict    the same for the weighted mean of the users
if nargin < 4, small = 0.05; end
if nargin < 5, sure = 3; end
if nargin < 6, near = 1; end
[K,U,P] = size(s.checked);
a.seen = wo_price(reshape(s.apparent,[1 K U P]),weight);
[a.price,a.doubt] = wo_price(s.member,weight);
none = wo_mean(s.alone);  a.none = none*weight(:);
a.total = zeros(K,P-U);  a.largest = a.total;  a.own = zeros(K,1);
for j = 1:P-U
    e = s.checked(:,:,U+j);
    a.total(:,j) = e*weight(:);  a.largest(:,j) = max(e,[],2);
end
for u = 1:U
    a.own = a.own + weight(u)*s.checked(:,u,u);
    a.own_step(u) = wo_best_step(s.member(:,:,u,u),s.alone(:,u),near);
end
a.verdict = statement(a.price,a.doubt,small,sure);
a.verdict(a.verdict < 0 & a.total >= a.none) = 0;            % plans that help nobody are no agreement
e = wo_total_error(s.member(:,:,:,U+1:U+3),weight);
[a.choice,a.choice_doubt] = wo_mean(e(:,:,1) - e(:,:,3));
[a.step,a.rule] = wo_best_step(e,s.alone*weight(:),near);
a.gain = 1 - wo_mean(h.shared)./wo_mean(h.alone);
[a.loss,a.unsure] = wo_mean(h.shared - h.own);
a.loses = statement(a.loss,a.unsure,small,sure);
[a.cost_of_all,a.cost_doubt] = wo_mean((h.shared - h.own)*weight(:));
a.cost_verdict = statement(a.cost_of_all,a.cost_doubt,small,sure);
end

function v = statement(price,doubt,small,sure)
% A price that is surely small counts as small, even if it is surely above zero.
v = zeros(size(price));
v(price > sure*doubt) = 1;
v(price + sure*doubt < small) = -1;
end
