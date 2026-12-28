function o = wo_standin(A,near,M,learn)
% A well that has to stop is replaced by the well with the highest correlation
% among its M(k) nearest neighbours, chosen and fitted in the years learn.
% Mean square errors over all wells, one row for every k:
%   1 claimed   2 without the stand-in
%   3 real, in the other years   4 without the stand-in
%   5 left out, choice repeated  6 left out, choice kept   7 left out, without the stand-in
other = setdiff(1:size(A,1),learn);
N = numel(learn);  K = numel(M);
o = zeros(K,7);
[j,r] = wo_best(A(learn,:),near,M);
s2 = var(A(learn,:),0,1);  m = mean(A(learn,:),1);
for k = 1:K
    o(k,1) = mean((1 - r(k,:).^2).*s2);
    o(k,2) = mean(s2);
    e = misfit(A,learn,other,j(k,:));
    o(k,3) = mean(e(:).^2);
    o(k,4) = mean(mean((A(other,:) - m).^2));
end
for i = 1:N
    keep = learn([1:i-1 i+1:N]);
    q = wo_best(A(keep,:),near,M);
    o(:,7) = o(:,7) + mean((A(learn(i),:) - mean(A(keep,:),1)).^2)/N;
    for k = 1:K
        o(k,5) = o(k,5) + mean(misfit(A,keep,learn(i),q(k,:)).^2)/N;
        o(k,6) = o(k,6) + mean(misfit(A,keep,learn(i),j(k,:)).^2)/N;
    end
end
end
function e = misfit(A,learn,other,j)
% Error in the years other of the straight line fitted in the years learn.
Y = A(learn,j);  Z = A(learn,:);
a = mean(Y,1);  b = mean(Z,1);
s = sum((Y - a).*(Z - b),1)./sum((Y - a).^2,1);
e = A(other,:) - b - s.*(A(other,j) - a);
end
