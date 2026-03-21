- steps that fixed it:

	- changed script-3 to use relative string instead eg asadmin.bat create-custom-resource --restype java.util.Properties --factoryclass org.glassfish.resources.custom.factory.PropertiesFactory --property file="/Downloads/payara-5.2022.5/payara5/glassfish/domains/domain1/config/sormas.properties" sormas/Properties

	- replaced the @Lock occurrences using remove-locks.bat

	- changed from postres 17 to 16. use local portable version

	- deleted artifacts in each module/targets, payara installation/{generated, osgi-cache}.. removed all sormas references in "%USERPROFILE%\Downloads\payara-5.2022.5\payara5\glassfish\domains\domain1\config\domain.xml". rerun script 1 for sormas-base to rebuild all

- credentials given by their maintainers:
	- username/password: admin/sadmin

- steps to run:
	- locate pgsql and run its start.bat
	- cd to project folder and run my-custom-deploy.bat sormar-ear
	- my-custom-deploy-step2 sormas-ear. in both cases, select "y" the first time for everything to be rebuilt
	- after both complete, run same for sormas-ui but without "y" ie use "n"
	- visit localhost:8080/sormas-ui/login