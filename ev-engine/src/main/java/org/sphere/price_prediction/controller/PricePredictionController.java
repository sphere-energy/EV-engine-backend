package org.sphere.price_prediction.controller;

import io.smallrye.common.annotation.Blocking;
import io.smallrye.mutiny.Uni;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.ws.rs.*;
import jakarta.ws.rs.core.MediaType;
import org.sphere.price_prediction.dto.request.PricePredictionRequest;
import org.sphere.price_prediction.dto.response.PricePredictionResponse;
import org.sphere.price_prediction.service.PricePredictionService;

@Path("/price_prediction")
@Produces(MediaType.APPLICATION_JSON)
@ApplicationScoped
public class PricePredictionController {
    private final PricePredictionService pricePredictionService;

    public PricePredictionController(PricePredictionService pricePredictionService) {
        this.pricePredictionService = pricePredictionService;
    }

    @POST
    @Blocking
    @Consumes(MediaType.APPLICATION_JSON)
    public Uni<PricePredictionResponse> getPricePrediction(PricePredictionRequest request) {
        return pricePredictionService.getPricePrediction(request);
    }
}
