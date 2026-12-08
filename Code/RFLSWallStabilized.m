function [FlashlampStruct] = RFLSWallStabilized(ElectricalStruct, timestep, steps)
    

    V_init = ElectricalStruct.V;
    L = ElectricalStruct.L;
    C = ElectricalStruct.C;
    K0 = ElectricalStruct.K0;

    function FL_ODE = myODE(t, x)
        I = x(1);
        A = [0 1;-1/(L*C) -K0/(2*L*sqrt(I))];
        FL_ODE = A*x;
    end

    [time_list, current_list] = ode78(@myODE, [0 timestep*steps], [0.01, V_init/L]);

    FlashlampStruct.currents = current_list(:,1);
    FlashlampStruct.currents_derivatives = current_list(:,2);
    FlashlampStruct.times = time_list;
    PlotAmperage(FlashlampStruct, L, C, K0);
end

function [] = PlotAmperage(FlashlampStruct, L, C, K0) 

    plot(FlashlampStruct.times, FlashlampStruct.currents)
    hold on;
    xlabel("Time (s)")
    ylabel("Current (A)")
    title({"Current vs Time for Single-Mesh RLC Flashlamp Circuit"; ...
        "L=" + L + "H, C=" + C + "F, and K0=" + K0 + " Ohm-Amp^{1/2}"})
    
end
