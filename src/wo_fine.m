function h = wo_fine(p,T,S,w,k,steps)
% Heads of one run with cells of half the size and several time steps in a week,
% given back as means over the original cells at the end of every week.
f = 2;
nx = f*p.nx;  ny = f*p.ny;  n = nx*ny;  dx = p.dx/f;  dt = p.dt/steps;
T = kron(T,ones(f));  T = T(:);
id = reshape(1:n,nx,ny);
a = [reshape(id(1:end-1,:),[],1); reshape(id(:,1:end-1),[],1)];
b = [reshape(id(2:end,:),[],1);   reshape(id(:,2:end),[],1)];
c = 2*T(a).*T(b)./(T(a) + T(b));
sea = zeros(n,1);  sea(id(1,:)) = 2*T(id(1,:));
in = zeros(n,1);   in(id(nx,:)) = dx;
q = zeros(p.nx,p.ny);  q(p.wellx,p.welly) = 1/numel(p.welly);
q = kron(q,ones(f))/f^2;  q = q(:);
K = sparse([a; b; a; b; (1:n)'],[b; a; a; b; (1:n)'],[-c; -c; c; c; sea],n,n);
year = 1:52;  extent = dx^2;
v = K\(extent*mean(w.recharge(year,k)) + in*mean(w.inflow(year,k)) + sea*mean(w.sea(year,k)) - q*mean(w.pump(year)));
o = symamd(K);
R = chol(K(o,o) + S*extent/dt*speye(n));  Rt = R';
h = zeros(p.nx,p.ny,p.weeks);
for i = 1:p.weeks
    s = extent*w.recharge(i,k) + in*w.inflow(i,k) + sea*w.sea(i,k) - q*w.pump(i);
    for j = 1:steps
        v(o) = R\(Rt\(S*extent/dt*v(o) + s(o)));
    end
    H = reshape(v,nx,ny);
    h(:,:,i) = (H(1:2:end,1:2:end) + H(2:2:end,1:2:end) + H(1:2:end,2:2:end) + H(2:2:end,2:2:end))/4;
end
end
