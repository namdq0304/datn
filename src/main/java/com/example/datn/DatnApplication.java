package com.example.datn;

import com.example.datn.config.TaoDatabaseNeuChuaCo;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class DatnApplication {

	public static void main(String[] args) {
		SpringApplication app = new SpringApplication(DatnApplication.class);
		// Máy mới: tự tạo database (vd VibeFlowDB) trước khi Hibernate tạo bảng
		app.addListeners(new TaoDatabaseNeuChuaCo());
		app.run(args);
	}

}
