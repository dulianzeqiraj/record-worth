function e = wo_total_error(member,weight)
% Weighted sum over the users: member holds the errors of members by amounts of money
% by users by networks, e those of members by amounts by networks.
[N,K,U,P] = size(member);  e = zeros(N,K,P);
for u = 1:U, e = e + weight(u)*reshape(member(:,:,u,:),[N K P]); end
end
