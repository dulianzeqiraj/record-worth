function [price,unsure] = wo_price(e,weight)
% Price of sharing: how much larger the errors of the users are, in the weighted
% mean, with a shared plan than with the plans that they would make alone.
%   e  errors, members (or 1) by steps by users by plans, plans as in wo_share
% price  steps by shared plans;  unsure  standard error of its mean over the members
[N,K,U,P] = size(e);
price = zeros(K,P-U);  unsure = price;
for k = 1:K
    d = zeros(N,P-U);
    for u = 1:U
        d = d + weight(u)*(reshape(e(:,k,u,U+1:P),N,P-U) - e(:,k,u,u));
    end
    [price(k,:),unsure(k,:)] = wo_mean(d);
end
end
