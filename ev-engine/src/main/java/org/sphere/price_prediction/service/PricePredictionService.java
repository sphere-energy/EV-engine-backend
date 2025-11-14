package org.sphere.price_prediction.service;

import io.smallrye.mutiny.Uni;
import org.sphere.price_prediction.dto.request.PricePredictionRequest;
import org.sphere.price_prediction.dto.response.PricePredictionResponse;

public interface PricePredictionService {
    Uni<PricePredictionResponse> getPricePrediction(PricePredictionRequest request);
}
