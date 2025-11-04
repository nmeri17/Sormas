steps that fixed it

- changed script-3 to use relative string instead eg asadmin.bat create-custom-resource --restype java.util.Properties --factoryclass org.glassfish.resources.custom.factory.PropertiesFactory --property file="/Downloads/payara-5.2022.5/payara5/glassfish/domains/domain1/config/sormas.properties" sormas/Properties

- replaced the @Lock occurrences using remove-locks.bat

- changed from postres 17 to 16. use local portable version

- deleted artifacts in each module/targets, payara installation/{generated, osgi-cache}.. removed all sormas references in "%USERPROFILE%\Downloads\payara-5.2022.5\payara5\glassfish\domains\domain1\config\domain.xml". rerun script 1 for sormas-base to rebuild all