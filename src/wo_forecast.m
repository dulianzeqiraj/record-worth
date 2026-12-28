function [mid,spread] = wo_forecast(o,w,record,G)
% Forecast of every goal from the readings of the planned records, with its
% standard deviation. The latter comes from the leave-one-out errors of the same
% records, because the apparent error is too small.
%   o, w     members;   record  numbers of the records;   G  readings (one row)
N = size(w.Z,1);
m = ismember(o.block,record);
[z,D] = wo_middle_of(w.Z);  g = mean(o.G(:,m),1);
A = (o.G(:,m) - g)./sqrt(o.r(m));
H = (A'*A + (N - 1)*eye(sum(m)))\A';
mid = z + (G(m) - g)./sqrt(o.r(m))*H*D;
left = zeros(N,numel(z));  q = o;
one = struct('name',{num2cell(1:numel(z))},'user',1:numel(z),'scale',ones(1,numel(z)));
for i = 1:N
    in = [1:i-1, i+1:N];
    q.G = o.G(in,:);
    left(i,:) = wo_try(q,w.Z(in,:),one,record,o.G(i,:),w.Z(i,:));
end
spread = sqrt(wo_mean(left));
end
