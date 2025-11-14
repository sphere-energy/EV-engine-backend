package org.sphere.price_prediction.dto.request;

import lombok.Data;

@Data
public class PricePredictionRequest {
    public Integer mileage;
    public Integer power;
    public Integer age;
}
