function e = wo_error(f,G,z)
% Mean square error of the update f for other cases (record G without noise,
% goal z); the noise of the instrument is added in its mean.
e = mean((z - f.zm - ((G - f.gm)./f.scale)*f.gain).^2) + f.noise;
end
