function h = wo_flow(p,T,S,w,k)
% Heads of run k of a block: weekly implicit steps, cells by weeks.
persistent I J a b n order west east well
if isempty(I)
    n = p.nx*p.ny;
    id = reshape(1:n,p.nx,p.ny);
    a = [reshape(id(1:end-1,:),[],1); reshape(id(:,1:end-1),[],1)];
    b = [reshape(id(2:end,:),[],1);   reshape(id(:,2:end),[],1)];
    I = [a; b; a; b; (1:n)'];  J = [b; a; a; b; (1:n)'];
    west = id(1,:)';  east = id(p.nx,:)';  well = id(p.wellx,p.welly)';
    c = ones(numel(a),1);
    order = symamd(sparse(I,J,[-c; -c; c; c; ones(n,1)]));
end
c = 2*T(a).*T(b)./(T(a) + T(b));                        % square cells
sea = zeros(n,1);  sea(west) = 2*T(west);
K = sparse(I,J,[-c; -c; c; c; sea],n,n);
extent = p.dx^2;
store = S*extent/p.dt;
f = zeros(n,1);  f(well) = 1/numel(well);
in = zeros(n,1); in(east) = p.dx;
year = 1:52;                                            % start: steady flow under the mean of the first year
q = extent*mean(w.recharge(year,k)) + in*mean(w.inflow(year,k)) + sea*mean(w.sea(year,k)) - f*mean(w.pump(year));
R = chol(K(order,order));
x = zeros(n,1);  x(order) = R\(R'\q(order));
R = chol(K(order,order) + store*speye(n));  Rt = R';
h = zeros(n,p.weeks);
v = x(order);  in = in(order);  sea = sea(order);  f = f(order);
for i = 1:p.weeks
    v = R\(Rt\(store*v + extent*w.recharge(i,k) + in*w.inflow(i,k) + sea*w.sea(i,k) - f*w.pump(i)));
    h(order,i) = v;
end
end
