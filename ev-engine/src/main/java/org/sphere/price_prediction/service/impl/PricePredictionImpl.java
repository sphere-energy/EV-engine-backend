package org.sphere.price_prediction.service.impl;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonMappingException;
import com.fasterxml.jackson.databind.ObjectMapper;

import io.smallrye.mutiny.Uni;
import io.vertx.mutiny.core.Vertx;
import io.vertx.mutiny.core.buffer.Buffer;
import io.vertx.mutiny.ext.web.client.HttpResponse;
import io.vertx.mutiny.ext.web.client.WebClient;
import jakarta.annotation.PostConstruct;
import jakarta.enterprise.context.ApplicationScoped;
import jakarta.inject.Inject;
import lombok.extern.slf4j.Slf4j;
import org.eclipse.microprofile.config.inject.ConfigProperty;
import org.sphere.price_prediction.dto.request.PricePredictionRequest;
import org.sphere.price_prediction.dto.response.PricePredictionResponse;
import org.sphere.price_prediction.service.PricePredictionService;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Slf4j
@ApplicationScoped
public class PricePredictionImpl implements PricePredictionService {

    @Inject
    Vertx vertx;

    @Inject
    ObjectMapper objectMapper;

    private WebClient webClient;

    @PostConstruct
    void init() {
        webClient = WebClient.create(vertx);
    }

    @Override
    public Uni<PricePredictionResponse> getPricePrediction(PricePredictionRequest request) {
        final String jsonBody;
        try {
            jsonBody = objectMapper.writeValueAsString(request);
        } catch (JsonProcessingException e) {
            return Uni.createFrom().failure(new IllegalArgumentException("Failed to serialize request", e));
        }

        // Use postAbs so the configured URL may be absolute (including https://)
        return webClient
                .postAbs("http://18.197.60.147:8000/predict")
                .putHeader("Content-Type", "application/json")
                .putHeader("Accept", "application/json")
                .sendBuffer(Buffer.buffer(jsonBody))
                .onItem().transform(this::handleResponse)
                ;
    }

    private PricePredictionResponse handleResponse(HttpResponse<Buffer> response) {
        int status = response.statusCode();
        String body = response.bodyAsString();

        if (status < 200 || status >= 300) {
            throw new RuntimeException("Inference server returned " + status + ": " + body);
        }

        try {
            // Deserialize the raw server response (list)
            Map<String, List<Double>> raw = objectMapper.readValue(body, new TypeReference<>() {});
            List<Double> predictionList = raw.get("prediction");

            if (predictionList == null || predictionList.isEmpty()) {
                throw new RuntimeException("Invalid prediction response: " + body);
            }

            // Map to your DTO
            PricePredictionResponse out = new PricePredictionResponse();
            out.setPredictedPrice(predictionList.get(0));
            return out;

        } catch (IOException e) {
            throw new RuntimeException("Failed to parse inference server response", e);
        }
    }

}
