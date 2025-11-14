-- ============================================================================
-- Electric Vehicle Database Schema (Normalized to 4NF)
-- Database: PostgreSQL
-- ============================================================================

-- Enable UUID extension for primary keys (optional but recommended)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- CORE ENTITIES
-- ============================================================================

-- Main vehicle table
CREATE TABLE vehicles (
    vehicle_id SERIAL PRIMARY KEY,
    manufacturer VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    variant VARCHAR(100),
    available_since DATE,
    platform VARCHAR(50),
    ev_dedicated_platform BOOLEAN,
    car_body VARCHAR(50),
    segment VARCHAR(50),
    seats INTEGER,
    isofix BOOLEAN,
    turning_circle_m DECIMAL(4,1),
    roof_rails BOOLEAN,
    heat_pump BOOLEAN,
    heat_pump_standard BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(manufacturer, model, variant)
);

-- ============================================================================
-- BATTERY SPECIFICATIONS
-- ============================================================================

CREATE TABLE batteries (
    battery_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    nominal_capacity_kwh DECIMAL(5,1),
    useable_capacity_kwh DECIMAL(5,1),
    battery_type VARCHAR(50),
    architecture_voltage INTEGER,
    number_of_cells INTEGER,
    cathode_material VARCHAR(20),
    pack_configuration VARCHAR(100),
    nominal_voltage DECIMAL(6,1),
    form_factor VARCHAR(50),
    battery_reference VARCHAR(100),
    warranty_years INTEGER,
    warranty_km INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

-- ============================================================================
-- PERFORMANCE SPECIFICATIONS
-- ============================================================================

CREATE TABLE performance_specs (
    performance_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    total_power_kw DECIMAL(6,1),
    total_power_ps INTEGER,
    total_torque_nm INTEGER,
    drive_type VARCHAR(20),
    acceleration_0_100_sec DECIMAL(4,1),
    top_speed_kmh INTEGER,
    electric_range_km INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

-- ============================================================================
-- DIMENSIONS AND WEIGHT
-- ============================================================================

CREATE TABLE dimensions_weight (
    dimension_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    length_mm INTEGER,
    width_mm INTEGER,
    width_with_mirrors_mm INTEGER,
    height_mm INTEGER,
    wheelbase_mm INTEGER,
    weight_unladen_kg INTEGER,
    gross_vehicle_weight_kg INTEGER,
    max_payload_kg INTEGER,
    cargo_volume_l INTEGER,
    cargo_volume_max_l INTEGER,
    cargo_volume_frunk_l INTEGER,
    roof_load_kg INTEGER,
    tow_hitch_possible BOOLEAN,
    towing_weight_unbraked_kg INTEGER,
    towing_weight_braked_kg INTEGER,
    vertical_load_max_kg INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

-- ============================================================================
-- CHARGING SPECIFICATIONS
-- ============================================================================

CREATE TABLE charging_home (
    charging_home_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    charge_port VARCHAR(20),
    port_location VARCHAR(50),
    charge_power_kw DECIMAL(4,1),
    charge_time_full VARCHAR(20),
    charge_speed_kmh INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

CREATE TABLE charging_fast (
    charging_fast_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    charge_port VARCHAR(20),
    port_location VARCHAR(50),
    charge_power_max_kw INTEGER,
    charge_power_10_80_kw INTEGER,
    charge_speed_kmh INTEGER,
    autocharge_supported BOOLEAN,
    plug_charge_supported BOOLEAN,
    supported_protocol VARCHAR(50),
    preconditioning_possible BOOLEAN,
    preconditioning_auto_nav BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

CREATE TABLE charging_options (
    charging_option_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    charging_point VARCHAR(50),
    max_power_kw INTEGER,
    avg_power_kw INTEGER,
    time_minutes INTEGER,
    rate_kmh INTEGER,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- BIDIRECTIONAL CHARGING
-- ============================================================================

CREATE TABLE bidirectional_charging (
    bidirectional_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    v2l_supported BOOLEAN,
    v2l_max_output_kw DECIMAL(5,1),
    v2l_exterior_outlets INTEGER,
    v2l_interior_outlets INTEGER,
    v2h_ac_supported BOOLEAN,
    v2h_ac_max_output_kw DECIMAL(5,1),
    v2h_dc_supported VARCHAR(20),
    v2g_ac_supported BOOLEAN,
    v2g_ac_max_output_kw DECIMAL(5,1),
    v2g_dc_supported VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

-- ============================================================================
-- RANGE AND EFFICIENCY
-- ============================================================================

CREATE TABLE range_efficiency (
    range_efficiency_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    real_range_km INTEGER,
    efficiency_whkm INTEGER,
    real_range_min_km INTEGER,
    real_range_max_km INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

CREATE TABLE range_estimates (
    estimate_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    condition_type VARCHAR(50) NOT NULL, -- 'City - Cold Weather', etc.
    range_km INTEGER,
    consumption_whkm INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id, condition_type)
);

CREATE TABLE wltp_ratings (
    wltp_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    rating_type VARCHAR(10) NOT NULL, -- 'TEL' or 'TEH'
    range_km INTEGER,
    rated_consumption_whkm INTEGER,
    vehicle_consumption_whkm INTEGER,
    co2_emissions_gkm INTEGER,
    rated_fuel_equivalent_l100km DECIMAL(3,1),
    vehicle_fuel_equivalent_l100km DECIMAL(3,1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id, rating_type)
);

-- ============================================================================
-- LONG DISTANCE SUITABILITY
-- ============================================================================

CREATE TABLE long_distance_specs (
    long_distance_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    rating DECIMAL(2,1),
    first_leg_distance_km INTEGER,
    charging_stop_km INTEGER,
    second_leg_distance_km INTEGER,
    total_distance_km INTEGER,
    first_leg_duration_min INTEGER,
    charging_stop_duration_min INTEGER,
    second_leg_duration_min INTEGER,
    total_duration_min INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id)
);

-- ============================================================================
-- PRICING AND AVAILABILITY (Multi-country support)
-- ============================================================================

CREATE TABLE countries (
    country_id SERIAL PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL UNIQUE,
    currency_code VARCHAR(3) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE vehicle_pricing (
    pricing_id SERIAL PRIMARY KEY,
    vehicle_id INTEGER NOT NULL REFERENCES vehicles(vehicle_id) ON DELETE CASCADE,
    country_id INTEGER NOT NULL REFERENCES countries(country_id) ON DELETE CASCADE,
    price_amount DECIMAL(12,2),
    available_to_order_since DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(vehicle_id, country_id)
);

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

CREATE INDEX idx_vehicles_manufacturer ON vehicles(manufacturer);
CREATE INDEX idx_vehicles_model ON vehicles(model);
CREATE INDEX idx_vehicles_available_since ON vehicles(available_since);
CREATE INDEX idx_vehicle_pricing_country ON vehicle_pricing(country_id);
CREATE INDEX idx_range_estimates_condition ON range_estimates(condition_type);
CREATE INDEX idx_wltp_ratings_type ON wltp_ratings(rating_type);

-- ============================================================================
-- TRIGGERS FOR UPDATED_AT
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_vehicles_updated_at
    BEFORE UPDATE ON vehicles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- EXAMPLE: INSERT DATA FOR THE PROVIDED MERCEDES-BENZ CLA 250+
-- ============================================================================

-- Insert countries
INSERT INTO countries (country_name, currency_code) VALUES
    ('United Kingdom', 'GBP'),
    ('The Netherlands', 'EUR'),
    ('Germany', 'EUR');

-- Insert vehicle
INSERT INTO vehicles (
    manufacturer, model, variant, available_since, platform, 
    ev_dedicated_platform, car_body, segment, seats, turning_circle_m,
    roof_rails, heat_pump, heat_pump_standard
) VALUES (
    'Mercedes-Benz', 'CLA', '250+', '2025-05-01', 'MB MMA',
    FALSE, 'Sedan', 'D - Large', 5, 11.2,
    FALSE, TRUE, TRUE
) RETURNING vehicle_id;

-- Assuming vehicle_id = 1 from above insert

-- Insert battery
INSERT INTO batteries (
    vehicle_id, nominal_capacity_kwh, useable_capacity_kwh, battery_type,
    architecture_voltage, cathode_material, warranty_years, warranty_km
) VALUES (
    1, 90.0, 85.0, 'Lithium-ion', 800, 'NCM', 8, 160000
);

-- Insert performance
INSERT INTO performance_specs (
    vehicle_id, total_power_kw, total_power_ps, total_torque_nm,
    drive_type, acceleration_0_100_sec, top_speed_kmh, electric_range_km
) VALUES (
    1, 200, 272, 335, 'Rear', 6.7, 210, 585
);

-- Insert dimensions
INSERT INTO dimensions_weight (
    vehicle_id, length_mm, width_mm, width_with_mirrors_mm, height_mm,
    wheelbase_mm, weight_unladen_kg, gross_vehicle_weight_kg, max_payload_kg,
    cargo_volume_l, cargo_volume_frunk_l, tow_hitch_possible,
    towing_weight_unbraked_kg, towing_weight_braked_kg, roof_load_kg
) VALUES (
    1, 4723, 1855, 2021, 1468, 2790, 2055, 2510, 530,
    405, 101, TRUE, 750, 1500, 0
);

-- Insert pricing
INSERT INTO vehicle_pricing (vehicle_id, country_id, price_amount, available_to_order_since)
SELECT 1, country_id, price, '2025-05-01'::DATE
FROM (VALUES 
    ('United Kingdom', 45615.00),
    ('The Netherlands', 58979.00),
    ('Germany', 55859.00)
) AS prices(country_name, price)
JOIN countries ON countries.country_name = prices.country_name;

-- Insert range efficiency
INSERT INTO range_efficiency (
    vehicle_id, real_range_km, efficiency_whkm, 
    real_range_min_km, real_range_max_km
) VALUES (
    1, 585, 145, 425, 835
);

-- Insert range estimates
INSERT INTO range_estimates (vehicle_id, condition_type, range_km, consumption_whkm)
VALUES 
    (1, 'City - Cold Weather', 535, 159),
    (1, 'Highway - Cold Weather', 425, 200),
    (1, 'Combined - Cold Weather', 480, 177),
    (1, 'City - Mild Weather', 835, 102),
    (1, 'Highway - Mild Weather', 560, 152),
    (1, 'Combined - Mild Weather', 680, 125);

-- Insert WLTP ratings
INSERT INTO wltp_ratings (
    vehicle_id, rating_type, range_km, rated_consumption_whkm,
    vehicle_consumption_whkm, co2_emissions_gkm, 
    rated_fuel_equivalent_l100km, vehicle_fuel_equivalent_l100km
) VALUES
    (1, 'TEL', 792, 122, 107, 0, 1.4, 1.2),
    (1, 'TEH', 694, 141, 122, 0, 1.6, 1.4);

-- Insert charging specs
INSERT INTO charging_home (
    vehicle_id, charge_port, port_location, charge_power_kw,
    charge_time_full, charge_speed_kmh
) VALUES (
    1, 'Type 2', 'Right Side - Rear', 11, '9h15m', 64
);

INSERT INTO charging_fast (
    vehicle_id, charge_port, port_location, charge_power_max_kw,
    charge_power_10_80_kw, charge_speed_kmh, autocharge_supported,
    plug_charge_supported, supported_protocol, preconditioning_possible,
    preconditioning_auto_nav
) VALUES (
    1, 'CCS', 'Right Side - Rear', 353, 235, 1530, TRUE,
    TRUE, 'ISO 15118-2', TRUE, TRUE
);

INSERT INTO charging_options (
    vehicle_id, charging_point, max_power_kw, avg_power_kw,
    time_minutes, rate_kmh, notes
) VALUES (
    1, 'CCS (350 kW DC)', 353, 235, 16, 1530, '†'
);

-- Insert bidirectional charging
INSERT INTO bidirectional_charging (
    vehicle_id, v2l_supported, v2h_ac_supported, v2h_dc_supported,
    v2g_ac_supported, v2g_dc_supported
) VALUES (
    1, FALSE, FALSE, 'Announced', FALSE, 'Announced'
);

-- Insert long distance specs
INSERT INTO long_distance_specs (
    vehicle_id, rating, first_leg_distance_km, charging_stop_km,
    second_leg_distance_km, total_distance_km, first_leg_duration_min,
    charging_stop_duration_min, second_leg_duration_min, total_duration_min
) VALUES (
    1, 5.0, 435, 0, 328, 763, 237, 15, 179, 431);

-- ============================================================================
-- USEFUL QUERIES
-- ============================================================================

-- Get complete vehicle information
CREATE OR REPLACE VIEW v_vehicle_complete AS
SELECT 
    v.*,
    b.useable_capacity_kwh,
    b.architecture_voltage,
    p.total_power_kw,
    p.acceleration_0_100_sec,
    re.real_range_km,
    re.efficiency_whkm,
    cf.charge_power_max_kw,
    cf.charge_power_10_80_kw
FROM vehicles v
LEFT JOIN batteries b ON v.vehicle_id = b.vehicle_id
LEFT JOIN performance_specs p ON v.vehicle_id = p.vehicle_id
LEFT JOIN range_efficiency re ON v.vehicle_id = re.vehicle_id
LEFT JOIN charging_fast cf ON v.vehicle_id = cf.vehicle_id;

-- Get pricing across all markets
CREATE OR REPLACE VIEW v_vehicle_pricing AS
SELECT 
    v.manufacturer,
    v.model,
    v.variant,
    c.country_name,
    c.currency_code,
    vp.price_amount,
    vp.available_to_order_since
FROM vehicles v
JOIN vehicle_pricing vp ON v.vehicle_id = vp.vehicle_id
JOIN countries c ON vp.country_id = c.country_id
ORDER BY v.manufacturer, v.model, c.country_name;