function [ElectricalStruct] = ArbitraryElectricalCharacteristics(timestep, steps, pulse_time, discharge_energy, lamp_length, fill_pressure, flashlamp_inner_diam, gas, C, L, V)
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

    %Anonymous function for resistance of flashlamp (wall stabilized)
    R_t = @(I_t) 1.28 * (lamp_length/flashlamp_inner_diam) * I_t^(-1/2);

    %Anonymous function for voltage across flashlamp (wall stabilized)
    V_t = @(I_t) 1.28 * (lamp_length/flashlamp_inner_diam) * sqrt(I_t);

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

    RFLSWallStabilized(ElectricalStruct, timestep, steps);
end
