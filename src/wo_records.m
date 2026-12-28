function o = wo_records(c,N,draws,len,sd,first)
% First field test: N wells teach how to use the record of another well.
% In every draw each well enters with one of its years, drawn at random. N wells
% are the members, all other wells are the cases on which the update is tried.
%   c      cases from wo_cases
%   len    lengths of the record in weeks, counted back from 31 March; a
%          negative length means the record of another well drawn at random
%   sd     error of the instrument in standard units of the well
%   first  number of the first stream of random numbers
% Results: o.as_is (draws by 10 by lengths, see wo_compare) and o.chosen (draws
% by 4 by lengths: real error, left-out error, claimed variance and the factor
% when the factor on the noise is chosen by the left-out check).
W = numel(unique(c.well));  K = numel(len);
o.as_is = zeros(draws,10,K);  o.chosen = zeros(draws,4,K);
u = wo_uniform(3*W,first + (1:draws),20261226);
member = 1:N;  other = N+1:W;
for i = 1:draws
    k = wo_once(c,u(1:W,i));
    [~,q] = sort(u(W + (1:W),i));  k = k(q);
    [~,q] = sort(u(2*W + (1:W),i));                     % partner for the record of another well
    z = c.goal(k);
    for j = 1:K
        if len(j) > 0
            G = c.record(k,end-len(j)+1:end);
        else
            G = c.record(k(q),end+len(j)+1:end);
        end
        r = sd^2*ones(1,abs(len(j)));
        o.as_is(i,:,j) = wo_compare(G,z,r,member,other);
        [a,e] = wo_factor(G(member,:),z(member),r,wo_factors());
        f = wo_fit(G(member,:),z(member),r,a);
        o.chosen(i,:,j) = [wo_error(f,G(other,:),z(other)) e f.claimed a];
    end
end
end
