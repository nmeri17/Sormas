package de.symeda.sormas.ui.security.config;

import javax.security.enterprise.authentication.mechanism.http.CustomFormAuthenticationMechanismDefinition;
import javax.security.enterprise.authentication.mechanism.http.LoginToContinue;

@CustomFormAuthenticationMechanismDefinition(
        loginToContinue = @LoginToContinue(
                loginPage = "/login",
                errorPage = "",  // Prevents error redirect loop
                useForwardToLogin = false
        )
)
public class SormasCustomAuthActivator {
    // This class does NOTHING except carry the annotation
    // It activates Soteria so that MultiAuthenticationMechanism is discovered
}