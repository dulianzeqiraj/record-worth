function g = wo_ground(p,z)
% Transmissivity fields and storage of a block of runs from normal random numbers.
persistent L
n = p.nx*p.ny;
if isempty(L)
    [j,i] = meshgrid(1:p.ny,1:p.nx);
    x = i(:)*p.dx;  y = j(:)*p.dx;
    d = sqrt((x*ones(1,n) - ones(n,1)*x').^2 + (y*ones(1,n) - ones(n,1)*y').^2);
    L = chol(p.varlnT*exp(-d/p.lenT) + 1e-9*eye(n))';
end
g.T = p.Tmed*exp(ones(n,1)*(p.Tsd*z(1,:)) + L*z(2 + (1:n),:));
g.S = p.Smed*exp(p.Ssd*z(2,:));
g.Tmean = p.Tmed*exp(p.Tsd*z(1,:));
end
