clear;
clc;

t = 0:0.01:10;

% --------------------------
% BLOCK DIAGRAM 1
% --------------------------
num1 = 1;

den1 = conv([1 1],[1 2]);
den1 = conv(den1,[1 3]);
den1 = conv(den1,[1 0.5]);

k = [0 0 0 0 0.1];   % match length of den1
den1 = den1 + k;

disp('Transfer Function - BD01:');
disp(num1);
disp(den1);

figure;
step_manual(num1, den1, t);
title('Step Response - BD01');
grid on;


% --------------------------
% FUNCTION
% --------------------------
function step_manual(num, den, t)

    n = length(den) - 1;
    x = zeros(n,1);
    y = zeros(size(t));
    dt = t(2) - t(1);

    for i = 1:length(t)
        u = 1;

        dx = zeros(n,1);
        dx(1) = -den(2)*x(1) - den(3)*x(2) - den(end)*x(end) + u;

        for k = 2:n
            dx(k) = x(k-1);
        end

        x = x + dx*dt;
        y(i) = x(1);
    end

    plot(t,y);

end