package org.sphere.common.model;

import io.quarkus.hibernate.reactive.panache.PanacheEntity;
import jakarta.persistence.Cacheable;
import jakarta.persistence.Entity;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Cacheable
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class Vehicle extends PanacheEntity {
    public Integer vehicleId;
    public String manufacturer;
    public String model;
    public String variant;
    public java.time.LocalDate availableSince;
    public String platform;
    public Boolean evDedicatedPlatform;
    public String carBody;
    public String segment;
    public Integer seats;
    public Boolean isofix;
    public java.math.BigDecimal turningCircleM;
    public Boolean roofRails;
    public Boolean heatPump;
    public Boolean heatPumpStandard;
}
