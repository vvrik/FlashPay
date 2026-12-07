package wraithen.flashpay.m7md;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import java.util.logging.Logger;


/**
 * FlashPay - An application, which you can
 * create an wallet and transfer money using
 * a phone number or email.
 * @author Mohammed Abd Elnaby Eldeeb
 * @version 1.0
 */

//annotate this class as entry for spring boot.
@SpringBootApplication
public class Main {

	//Logger to log events or anything i want :)
	private static final Logger log = Logger.getLogger("[SERVICES]: "); //instance

	//main method the main door for our application
	public static void main(String[] args) {
		//start the spring application and services using this run method.
		SpringApplication.run(Main.class, args);
		//log that the application started in the console.
		log.info("FlashPay has been started.");

	}

	//a method for our log instance.
	public static Logger getLogger() {
		return log;
	}
}