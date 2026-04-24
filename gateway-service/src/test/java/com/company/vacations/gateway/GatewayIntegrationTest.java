package com.company.vacations.gateway;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.client.TestRestTemplate;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class GatewayIntegrationTest {
  // Local server port for building absolute URLs in tests
  @org.springframework.boot.test.web.server.LocalServerPort
  private int port;
  static class VacationRequestDTO {
    public String employeeId;
    public String area;
    public String startDate;
    public String endDate;
  }

  @Test
  void postVacationAndHistoryShouldWork() throws Exception {
    VacationRequestDTO dto = new VacationRequestDTO();
    dto.employeeId = "E2";
    dto.area = "soporte";
    dto.startDate = "2026-05-22";
    dto.endDate = "2026-05-24";

    HttpHeaders headers = new HttpHeaders();
    headers.setContentType(MediaType.APPLICATION_JSON);
    String body = new ObjectMapper().writeValueAsString(dto);
    HttpEntity<String> entity = new HttpEntity<>(body, headers);

    // Use basic auth credentials and absolute URLs for the embedded server
    TestRestTemplate restWithAuth = new TestRestTemplate("employee", "password");
    String baseUrl = "http://localhost:" + port;
    ResponseEntity<String> post = restWithAuth.postForEntity(baseUrl + "/vacations", entity, String.class);
    assertTrue(post.getStatusCode().is2xxSuccessful());

    ResponseEntity<String> history = restWithAuth.getForEntity(baseUrl + "/vacations/history", String.class);
    assertTrue(history.getStatusCode().is2xxSuccessful());
  }
}
