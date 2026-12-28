function o = wo_compare(G,z,r,member,other)
% One ensemble: what the members claim and what happens with other cases.
% Mean square errors with and without the record, in this order:
%   1 claimed      2 the same without the record
%   3 real         4 without the record
%   5 corrected    6 without the record
%   7 left out     8 without the record
%   9 d            10 noise part
f = wo_fit(G(member,:),z(member),r);
N = f.N;
o = zeros(1,10);
o(1) = f.claimed;  o(2) = f.prior;
o(3) = wo_error(f,G(other,:),z(other));  o(4) = mean((z(other) - f.zm).^2);
o(5) = wo_corrected(f);  o(6) = (1 + 1/N)*f.prior;
o(7) = mean(wo_leftout(G(member,:),z(member),r));  o(8) = N/(N - 1)*f.prior;
o(9) = f.d;  o(10) = f.noise;
end
