FROM wazuh/wazuh-manager:4.8.0
COPY config/ossec.conf /var/ossec/etc/ossec.conf
COPY rules/local_rules.xml /var/ossec/etc/rules/local_rules.xml
COPY lists/software-prohibido /var/ossec/etc/lists/software-prohibido
COPY lists/dominios-mineria /var/ossec/etc/lists/dominios-mineria
RUN chown -R wazuh:wazuh /var/ossec/etc/rules/local_rules.xml /var/ossec/etc/lists/
