package com.example.demo;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest(properties = "spring.datasource.url=jdbc:h2:mem:veterinaria_prueba")
class DemoApplicationTests {

	@Test
	void contextLoads() {
	}

}

