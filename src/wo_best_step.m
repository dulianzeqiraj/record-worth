function [k,j] = wo_best_step(member,alone,near)
% Choice of a network by its leave-one-out errors: the cheapest one whose error is
% at most one standard error above the smallest. More records than needed cost money,
% and the smallest of many uncertain errors is too good.
%   member   errors of every member, weighted sum of the users (members by amounts of
%            money by kinds of networks);   alone   errors without any record
%   near     number of standard errors (standard 1; 0 gives the smallest error)
% k amount of money, j kind. k is zero if no network is better than no record.
if nargin < 3, near = 1; end
total = wo_mean(member);  total = reshape(total,size(member,2),[]);
[e,i] = min(total(:));  [k,j] = ind2sub(size(total),i);
if e >= wo_mean(alone), k = 0;  j = 1;  return, end
[more,doubt] = wo_mean(member - member(:,k,j));
more = reshape(more,size(total));  doubt = reshape(doubt,size(total));
total(more > near*doubt) = Inf;
k = find(any(isfinite(total),2),1);  [~,j] = min(total(k,:));
end
