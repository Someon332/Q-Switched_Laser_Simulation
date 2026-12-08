function [ElectricalStruct] = CalculateElectricalCharacteristics(timestep, steps, pulse_time, discharge_energy, lamp_length, fill_pressure, flashlamp_inner_diam, gas)
    %pulse_time: t_p, desired pulse time of the flashlamp, s
    %discharge_energy: E0, desired discharge energy of the capacitor bank, J
    %lamp_length: S, length of arc, mm
    %fill_pressure: F, gas pressure, torr
    %flashlamp_inner_diam: d, inner diameter, mm
    %gas: 'xenon' only, determines constant, torr
    %----Given above, derived below----
    %C: Capacitance of PFN, F
    %L: Inductance of PFN, H
    %V: Voltage capacitors must be charged to, V
    %K0: Lamp-impedance value, Ohm*ampere^-1/2

    %G is a constant determined by fill gas
    if strcmpi(gas, 'xenon')
        G = 450;
    else
        G = NaN;
    end

    %Calculate lamp-impedance parameter
    K0 = 1.28*((fill_pressure/G)^.2)*(lamp_length/flashlamp_inner_diam);

    %Calculate L, C, V values
    C = (.09*discharge_energy*(pulse_time^2/K0^4))^(1/3);
    L = pulse_time^2/(9*C);
    V = (2*discharge_energy/C)^(1/2);

    %Anonymous function for resistance of flashlamp (wall stabilized)
    R_t = @(I_t) K0 ./ sqrt(I_t);

    %Anonymous function for voltage across flashlamp (wall stabilized)
    V_t = @(I_t) K0 .* sqrt(I_t);

    %Anonymous function for power using I and V
    %P_IV_t = @(I_t, V_t) I_t * V_t;

    %Anonymous function for power using I and R
    %P_IR_t = @(I_t, R_t) R_t * I_t^2;

    ElectricalStruct.t_p = pulse_time;
    ElectricalStruct.E0 = discharge_energy;
    ElectricalStruct.S = lamp_length;
    ElectricalStruct.F = fill_pressure;
    ElectricalStruct.d = flashlamp_inner_diam;
    ElectricalStruct.G = G;
    ElectricalStruct.K0 = K0;
    ElectricalStruct.C = C;
    ElectricalStruct.L = L;
    ElectricalStruct.V = V;
    ElectricalStruct.Rt = R_t;
    ElectricalStruct.Vt = V_t;
    %ElectricalStruct.PIVt = P_IV_t;
    %ElectricalStruct.PIRt = P_IR_t;

    RFLSWallStabilized(ElectricalStruct, timestep, steps);
end
