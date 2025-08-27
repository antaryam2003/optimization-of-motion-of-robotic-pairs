function fourbar_simulation_configwise
close all; clear; clc;

% Fixed ground link (O at [0,0], C at [L0,0])
L0 = 7;

% Sweep crank input angle (finer steps for smooth motion)
theta2 = 0:2:360; 
theta2_rad = deg2rad(theta2);

% Define configurations: L1 = crank, L2 = coupler (fixed), L3 = rocker
L2 = 4.5;  % fixed coupler length
configs = [3 7.5;   % [L1, L3]
           4 6; 
           2.5 8];

for cfg = 1:size(configs,1)
    L1 = configs(cfg,1);    % crank length OA
    L3 = configs(cfg,2);    % rocker BC

    % Create a video writer for this configuration
    videoName = sprintf('fourbar_fullcycle_cfg_%d.avi', cfg);
    v = VideoWriter(videoName);
    v.FrameRate = 100; % smooth video
    open(v);

    fig = figure('Name', sprintf('Config %d', cfg));
    set(fig, 'Color', 'w');

    % Previous point B for branch continuity
    Bprev = [NaN, NaN];

    for k = 1:numel(theta2_rad)
        t2 = theta2_rad(k);

        % Ground points
        O = [0, 0];
        C = [L0, 0];

        % Point A (crank end)
        A = O + L1*[cos(t2), sin(t2)];

        % Find intersection points for point B
        [B1, B2, ok] = circle_intersections(A, L2, C, L3);

        if ~ok
            if ~any(isnan(Bprev))
                B = Bprev;
            else
                continue;
            end
        else
            if any(isnan(Bprev))
                if B1(2) >= B2(2)
                    B = B1;
                else
                    B = B2;
                end
            else
                if norm(B1 - Bprev) <= norm(B2 - Bprev)
                    B = B1;
                else
                    B = B2;
                end
            end
        end

        Bprev = B; % Update for next step

        % Calculate angles θ3 and θ4 using atan2
        theta3 = atan2(B(2)-A(2), B(1)-A(1));
        theta4 = atan2(B(2)-C(2), B(1)-C(1));

        % ---- Plot the mechanism ----
        clf(fig);
        hold on;

        % Links
        plot([O(1) A(1)], [O(2) A(2)], 'r-', 'LineWidth', 2); % OA (crank)
        plot([A(1) B(1)], [A(2) B(2)], 'g-', 'LineWidth', 2); % AB (coupler)
        plot([B(1) C(1)], [B(2) C(2)], 'b-', 'LineWidth', 2); % BC (rocker)
        plot([O(1) C(1)], [O(2) C(2)], 'k--', 'LineWidth', 1); % base (OC)

        % Joints
        plot(O(1), O(2), 'ko', 'MarkerFaceColor', 'k');
        plot(A(1), A(2), 'ko', 'MarkerFaceColor', 'k');
        plot(B(1), B(2), 'ko', 'MarkerFaceColor', 'k');
        plot(C(1), C(2), 'ko', 'MarkerFaceColor', 'k');

        % Title with angles
        title(sprintf('Config %d | L1=%.2f, L2=%.2f, L3=%.2f | θ₂=%3.0f°', ...
            cfg, L1, L2, L3, rad2deg(t2)));

        axis equal;
        axis([-5 15 -5 10]);
        grid on;
        hold off;
        drawnow;

        % Write frame to video
        frame = getframe(fig);
        if ~isempty(frame.cdata)
            writeVideo(v, frame);
        end
    end

    close(v);
    close(fig);
    fprintf('Video saved: %s\n', videoName);
end

disp('All configuration videos generated successfully.');

end

% ---------------- Helper: Circle-circle intersection ----------------
function [P1, P2, ok] = circle_intersections(C1, r1, C2, r2)
    x1 = C1(1); y1 = C1(2);
    x2 = C2(1); y2 = C2(2);

    dx = x2 - x1;
    dy = y2 - y1;
    d = hypot(dx, dy);

    tol = 1e-9;
    if d > r1 + r2 + tol || d < abs(r1 - r2) - tol
        P1 = [NaN, NaN];
        P2 = [NaN, NaN];
        ok = false;
        return;
    end

    a = (r1^2 - r2^2 + d^2) / (2*d);
    h = sqrt(max(r1^2 - a^2, 0));

    xm = x1 + a*dx/d;
    ym = y1 + a*dy/d;

    rx = -dy * (h/d);
    ry = dx * (h/d);

    P1 = [xm + rx, ym + ry];
    P2 = [xm - rx, ym - ry];
    ok = true;
end
