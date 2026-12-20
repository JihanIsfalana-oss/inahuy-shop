package shop.inahuy.auth;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest
@EnabledIfEnvironmentVariable(named = "AUTH_DB_PASSWORD", matches = ".+")
class AuthServiceTests {

	@Test
	void contextLoads() {
	}

}