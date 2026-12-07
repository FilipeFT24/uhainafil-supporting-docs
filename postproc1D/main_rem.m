clear;
clc;
close all;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
dim  = 1;
test = 5;
path = "/gpfs/scratch/fortetenreiro/run";
switch dim
    case 1
        tname = [...
            "", "", "", "", "Grilli", "Walkley", "Kennedy", "Shelf", "", "SBar"];
        switch test
            case 5
                %----------------------------------------------------------
		G     = 9.81;
                h0    = 0.44;
                val1  = sqrt(h0./G);
                namei = ["R0_c", "R1_c", "R2_c", "R3_c", "R4_c"];
                nameo = ["X0_c", "X1_c", "X2_c", "X3_c", "X4_c"];
                nf    = 3001;
                ns    = 6;
                %----------------------------------------------------------
            case 6
                %----------------------------------------------------------
		G     = 9.81;
                h0    = 0.7;
                val1  = 1;
                namei = ["R0_a", "R0_b", "R1_a", "R1_b", "R2_a", "R2_b", "R3_a", "R3_b", "R4_a", "R4_b"];
                nameo = ["X0_a", "X0_b", "X1_a", "X1_b", "X2_a", "X2_b", "X3_a", "X3_b", "X4_a", "X4_b"];
                nf    = 3001;
                ns    = 4;
                %----------------------------------------------------------
            case 7
                %----------------------------------------------------------
		G     = 9.81;
                h0    = 1;
                val1  = 1;
                namei = ["R0", "R1", "R2", "R3", "R4"];
                nameo = ["X0", "X1", "X2", "X3", "X4"];
                nf    = 1437;
                ns    = 10001;
                %----------------------------------------------------------
            case 10
                %----------------------------------------------------------
		G     = 9.81;
                h0    = 0.44;
                val1  = 0.01;
		%     = 0.0205;
                namei = ["R0_a", "R0_b", "R1_a", "R1_b", "R2_a", "R2_b", "R3_a", "R3_b", "R4_a", "R4_b"];
                nameo = ["X0_a", "X0_b", "X1_a", "X1_b", "X2_a", "X2_b", "X3_a", "X3_b", "X4_a", "X4_b"];
                nf    = 600;
                ns    = 3000;
                %----------------------------------------------------------
            otherwise
                return
        end
        for i = 1:size(namei, 2)
            Xh = zeros(nf, 1+ns);
            for j = 2:ns+1
                fid = fopen(sprintf("%s/%s/visu/%s/data/G_%04d.txt", path, tname(1, test), namei(1, i), j-2), 'r');
                if fid ~= -1
                    val       = fscanf(fid, "%f %f %*f", [2, Inf]).';
                    val(:, 2) = val(:, 2)./h0-1;
                    if j == 2
                        Xh(:, 1) = val(:, 1)./val1;
                        Xh(:, j) = val(:, 2);
                    else
                        Xh(:, j) = val(:, 2);
                    end
                    fclose(fid);
                else
                    disp("ERROR");
                end
                disp(j);
            end
            save(sprintf("%s/%s/visu/%s.mat", path, tname(1, test), nameo(1, i)), "Xh", "-v7.3");
        end
    case 2
        tname = [...
            "Vortex", "", "", "Wg2D", "Whalin", "Berkhoff", "CK", "VB"];
        switch test
            case 4
                %----------------------------------------------------------
                h0    = 0.45;
                A0    = 0.0232;
                path  = "/gpfs/scratch/fortetenreiro/run/Wg2D/visu";
                namei = ["R3_1b"];
                nameo = ["X3_1b"];
                nf    = 1801;
                ns    = 2000;
                %     = 3000;
                %     = 4000;
                %----------------------------------------------------------
            case 5
                %----------------------------------------------------------
                h0    = 0.4572;
                A0    = 0.0075;
                %     = 0;
                %     = 0;
                %     = 0;
                %     = 0;
                %     = 0;
                %     = 0;
                %     = 0;
                path  = "/gpfs/scratch/fortetenreiro/run/Whalin/visu";
                namei = ["R4C_M3_P3"];
                nameo = ["X4C_M3_P3"];
                nf    = 600;
                ns    = 5000;
            case 6
                %----------------------------------------------------------
                h0    = 0.45;
                A0    = 0.0232;
                path  = "/gpfs/scratch/fortetenreiro/run/Berkhoff/visu";
                namei = ["R4_M3_P3"];
                nameo = ["X4_M3_P3"];
                nf    = 600;
                ns    = 12012;
                %----------------------------------------------------------
            case 7
                %----------------------------------------------------------
                h0    = 0.45;
                A0    = 0.01165;
                path  = "/gpfs/scratch/fortetenreiro/run/CK/visu";
                namei = ["R4_M3_P3"];
                nameo = ["X4_M3_P3"];
                nf    = 600;
                ns    = 10415;
                %----------------------------------------------------------
            case 8
                %----------------------------------------------------------
                h0    = 0.4572;
                A0    = 0.024;
                path  = "/gpfs/scratch/fortetenreiro/run/VB/visu";
                namei = ["R4_M3_P3"];
                nameo = ["X4_M3_P3"];
                nf    = 600;
                ns    = 11907;
                %----------------------------------------------------------
            otherwise
                return
        end
        for i = 1:size(namei, 2)
            Xh = zeros(nf, 1+ns);
            for j = 2:ns+1
                fid = fopen(sprintf("%s/%s/data/G_%04d.txt", path, namei(1, i), j-2), 'r');
                if fid ~= -1
                    val       = fscanf(fid, "%f %f %*f %*f", [2, Inf]).';
                    val(:, 2) = (val(:, 2)-h0)./A0;
                    if j == 2
                        Xh(:, 1) = val(:, 1);
                        Xh(:, j) = val(:, 2);
                    else
                        Xh(:, j) = val(:, 2);
                    end
                    fclose(fid);
                else
                    disp("ERROR");
                end
                disp(j);
            end
            save(sprintf("%s/%s.mat", path, nameo(1, i)), "Xh", "-v7.3");
        end
    otherwise
        return
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%