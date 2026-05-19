# OBSERVER Future Scalability

## Multi-Node Elasticsearch

Move from a single node to three master-eligible nodes and at least two data nodes. Add dedicated ingest nodes when Logstash and pipeline processing become CPU constrained.

## Threat Intelligence

Replace local IOC YAML matching with MISP, OpenCTI, TAXII feeds, or Elastic threat intelligence integrations. Add feed aging, confidence, source, and expiry metadata.

## SOAR

Integrate alert webhooks with a SOAR platform for enrichment, ticketing, host isolation requests, account disablement, and evidence collection.

## Machine Learning

Add anomaly jobs for rare process execution, unusual user logon times, unusual outbound destinations, and host risk spikes once sufficient baseline data exists.

## Sigma Support

Store Sigma rules in source control and transpile them into Kibana KQL/EQL using a CI validation step. Track rule parity and exceptions.

## Elastic Agent Migration

Filebeat `winlog` input satisfies this project requirement, but Elastic Agent or Winlogbeat is the recommended long-term operational path for managed Windows event collection, central policy management, and supported integrations.

