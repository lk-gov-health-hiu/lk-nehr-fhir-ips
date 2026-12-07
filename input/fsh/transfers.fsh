// Inpatient transfers, referrals and back-referrals between health institutions.
// Proposed by HIU for review by the Interoperability Group (December 2026).
// See input/pagecontent/transfers-and-referrals.md for the workflow.

// ---------------------------------------------------------------------------
// Terminology
// ---------------------------------------------------------------------------

CodeSystem: CSReferralCategory
Id: cs-referral-category
Title: "Referral and Transfer Category"
Description: "The type of a referral or transfer of a patient from one health institution or service to another."
* ^experimental = false
* ^caseSensitive = true
* #referral "Referral" "The patient is referred to another institution or service (for example a specialist clinic) for an opinion, investigation or management. The patient is not an inpatient transfer."
* #back-referral "Back-referral" "The patient is sent back to the referring institution or service (for example the referring clinic or primary care) with a plan of care."
* #inpatient-transfer "Inpatient transfer" "An admitted patient is transferred to another hospital for continued inpatient care."
* #return-transfer "Return transfer" "An admitted patient who was transferred is sent back to the original hospital for continued inpatient care."

ValueSet: VSReferralCategory
Id: vs-referral-category
Title: "Referral and Transfer Category"
Description: "All referral and transfer categories."
* ^experimental = false
* include codes from system CSReferralCategory

ValueSet: VSTransferCategory
Id: vs-transfer-category
Title: "Inpatient Transfer Category"
Description: "The categories for an inpatient transfer between hospitals."
* ^experimental = false
* CSReferralCategory#inpatient-transfer
* CSReferralCategory#return-transfer

CodeSystem: CSTransferReason
Id: cs-transfer-reason
Title: "Inpatient Transfer Reason"
Description: "The administrative reason why an admitted patient is transferred to another hospital. The clinical reason goes in ServiceRequest.reasonCode or reasonReference."
* ^experimental = false
* ^caseSensitive = true
* #higher-level-care "Higher level of care" "The patient needs a level of care that the sending hospital cannot give (for example ICU or a specialist unit)."
* #specialty-not-available "Specialty not available" "The specialty or specialist that the patient needs is not available at the sending hospital."
* #investigation-procedure "Investigation or procedure" "The patient needs an investigation or procedure that is not available at the sending hospital."
* #bed-not-available "Bed not available" "No suitable bed is available at the sending hospital."
* #step-down-care "Step-down care" "The patient no longer needs the level of care at the sending hospital and continues care nearer to home."
* #patient-request "Patient or family request" "The patient or the family asks for the transfer."
* #other "Other" "Another reason. Give the details in the note."

ValueSet: VSTransferReason
Id: vs-transfer-reason
Title: "Inpatient Transfer Reason"
Description: "The administrative reasons for an inpatient transfer."
* ^experimental = false
* include codes from system CSTransferReason

CodeSystem: CSTransferRejectionReason
Id: cs-transfer-rejection-reason
Title: "Transfer or Referral Rejection Reason"
Description: "The reason why the receiving institution does not accept a transfer or referral."
* ^experimental = false
* ^caseSensitive = true
* #no-bed "No bed available" "The receiving hospital has no suitable bed."
* #service-not-available "Service not available" "The requested service or specialty is not available now."
* #more-information-needed "More information needed" "The receiving institution needs more clinical information before it can decide."
* #wrong-institution "Wrong institution" "The request should go to a different institution."
* #other "Other" "Another reason. Give the details in Task.statusReason.text."

ValueSet: VSTransferRejectionReason
Id: vs-transfer-rejection-reason
Title: "Transfer or Referral Rejection Reason"
Description: "The reasons why a transfer or referral is not accepted."
* ^experimental = false
* include codes from system CSTransferRejectionReason

Extension: TransferReason
Id: transfer-reason
Title: "Transfer Reason"
Description: "The administrative reason for an inpatient transfer."
Context: ServiceRequest
* value[x] only CodeableConcept
* valueCodeableConcept from VSTransferReason (extensible)

// ---------------------------------------------------------------------------
// Profiles
// ---------------------------------------------------------------------------

Profile: TransferServiceRequest
Parent: GenericServiceRequest
Id: transfer-request
Title: "Inpatient Transfer Request"
Description: "The order to transfer an admitted patient from the sending hospital to a receiving hospital. The sending hospital creates it. A TransferTask tracks its progress."
* category 1..1
* category from VSTransferCategory (required)
* category ^short = "inpatient-transfer | return-transfer"
* code = $SCT#19712007
* code.text = "Patient transfer to another health care facility"
* extension contains TransferReason named transferReason 0..1 MS
* priority 1..1
* priority ^short = "routine | urgent | asap | stat"
* authoredOn 1..1
* subject only Reference(IPSPatient)
* encounter only Reference(TargetFacilityEncounter)
* encounter ^short = "The inpatient encounter at the sending hospital"
* requester ^short = "The doctor who orders the transfer"
* performer 1..1
* performer only Reference(ServiceProvider)
* performer ^short = "The receiving hospital (HIN)"
* performerType 0..1 MS
* performerType ^short = "The specialty that must receive the patient"
* reasonCode 0..* MS
* reasonCode ^short = "The clinical reason (diagnosis or problem)"
* reasonReference 0..* MS
* reasonReference ^short = "The clinical reason as a Condition or Observation"
* supportingInfo 0..* MS
* supportingInfo ^short = "The clinical summary, recent results and current medications"
* note 0..* MS

Profile: TransferTask
Parent: GenericTask
Id: transfer-task
Title: "Inpatient Transfer Task"
Description: "Tracks an inpatient transfer from request to arrival. The sending hospital creates it with status 'requested'. The receiving hospital (the owner) updates the status."
* focus 1..1
* focus only Reference(TransferServiceRequest)
* for only Reference(IPSPatient)
* owner 1..1
* owner only Reference(ServiceProvider)
* owner ^short = "The receiving hospital: it must act on the task"
* priority 0..1 MS
* statusReason 0..1 MS
* statusReason from VSTransferRejectionReason (extensible)
* statusReason ^short = "Why the transfer is rejected, cancelled or failed"
* businessStatus 0..1 MS
* businessStatus ^short = "A local status, for example 'bed allocated'"
* lastModified 1..1
* output 0..* MS
* output ^short = "When completed: a reference to the new encounter at the receiving hospital"

// ---------------------------------------------------------------------------
// Examples
// ---------------------------------------------------------------------------

Instance: ReceivingHospitalExample
InstanceOf: ServiceProvider
Usage: #example
Title: "Receiving Hospital"
Description: "The hospital that receives a transferred patient."
* identifier[HIN].value = "facility2"
* identifier[HIN].system = "http://fhir.health.gov.lk/ips/identifier/hin"
* identifier[HIN].type.coding.code = #XX
* identifier[HIN].type.coding.system = "http://terminology.hl7.org/CodeSystem/v2-0203"
* identifier[HIN].type.text = "Organization identifier"
* name = "Receiving Teaching Hospital"

Instance: SendingInpatientEncounterExample
InstanceOf: TargetFacilityEncounter
Usage: #example
Title: "Inpatient Encounter at the Sending Hospital"
Description: "The admission at the sending hospital. It is closed with a discharge disposition of 'other-hcf' and the receiving hospital as the destination."
* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#IMP "inpatient encounter"
* subject = Reference(PatientExample)
* period.start = "2026-12-01T10:00:00+05:30"
* period.end = "2026-12-03T09:30:00+05:30"
* reasonCode[+] = $SCT#22298006 "Myocardial infarction"
* location[+].location = Reference(ProvidersLocationExample)
* participant[+].individual = Reference(GeneralPractitionerExample)
* hospitalization.dischargeDisposition = http://terminology.hl7.org/CodeSystem/discharge-disposition#other-hcf "Other healthcare facility"
* hospitalization.destination = Reference(ReceivingHospitalExample)
* serviceProvider = Reference(OrganizationExample)

Instance: ReceivingInpatientEncounterExample
InstanceOf: TargetFacilityEncounter
Usage: #example
Title: "Inpatient Encounter at the Receiving Hospital"
Description: "The new admission at the receiving hospital. It is based on the transfer request."
* status = #in-progress
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#IMP "inpatient encounter"
* subject = Reference(PatientExample)
* basedOn = Reference(TransferServiceRequestExample)
* period.start = "2026-12-03T12:15:00+05:30"
* reasonCode[+] = $SCT#22298006 "Myocardial infarction"
* location[+].location = Reference(ProvidersLocationExample)
* participant[+].individual = Reference(GeneralPractitionerExample)
* hospitalization.origin = Reference(OrganizationExample)
* hospitalization.admitSource = http://terminology.hl7.org/CodeSystem/admit-source#hosp-trans "Transferred from other hospital"
* serviceProvider = Reference(ReceivingHospitalExample)

Instance: TransferServiceRequestExample
InstanceOf: TransferServiceRequest
Usage: #example
Title: "Inpatient Transfer Request"
Description: "A request to transfer a patient with a myocardial infarction to a hospital with a cardiology unit."
* status = #active
* intent = #order
* priority = #urgent
* category = CSReferralCategory#inpatient-transfer "Inpatient transfer"
* code = $SCT#19712007
* code.text = "Patient transfer to another health care facility"
* extension[transferReason].valueCodeableConcept = CSTransferReason#specialty-not-available "Specialty not available"
* subject = Reference(PatientExample)
* encounter = Reference(SendingInpatientEncounterExample)
* authoredOn = "2026-12-03T08:00:00+05:30"
* occurrenceDateTime = "2026-12-03T09:30:00+05:30"
* requester = Reference(GeneralPractitionerExample)
* performer = Reference(ReceivingHospitalExample)
* performerType = $SCT#394579002 "Cardiology"
* reasonCode[+] = $SCT#22298006 "Myocardial infarction"
* note[+].text = "Needs urgent cardiology review and coronary angiography."

Instance: TransferTaskExample
InstanceOf: TransferTask
Usage: #example
Title: "Inpatient Transfer Task (accepted)"
Description: "The receiving hospital has accepted the transfer and allocated a bed."
* status = #accepted
* intent = #order
* priority = #urgent
* businessStatus.text = "Bed allocated in cardiology ward"
* focus = Reference(TransferServiceRequestExample)
* for = Reference(PatientExample)
* encounter = Reference(SendingInpatientEncounterExample)
* authoredOn = "2026-12-03T08:00:00+05:30"
* lastModified = "2026-12-03T08:40:00+05:30"
* requester = Reference(GeneralPractitionerExample)
* owner = Reference(ReceivingHospitalExample)
* location = Reference(ProvidersLocationExample)

Instance: TransferTaskCompletedExample
InstanceOf: TransferTask
Usage: #example
Title: "Inpatient Transfer Task (completed)"
Description: "The patient has arrived at the receiving hospital. The output points to the new encounter."
* status = #completed
* intent = #order
* priority = #urgent
* focus = Reference(TransferServiceRequestExample)
* for = Reference(PatientExample)
* encounter = Reference(SendingInpatientEncounterExample)
* authoredOn = "2026-12-03T08:00:00+05:30"
* lastModified = "2026-12-03T12:20:00+05:30"
* requester = Reference(GeneralPractitionerExample)
* owner = Reference(ReceivingHospitalExample)
* location = Reference(ProvidersLocationExample)
* output[+].type.text = "Encounter at the receiving hospital"
* output[=].valueReference = Reference(ReceivingInpatientEncounterExample)

Instance: BackReferralServiceRequestExample
InstanceOf: GeneralReferralServiceRequest
Usage: #example
Title: "Back-referral to the Referring Clinic"
Description: "A specialist clinic sends the patient back to the referring clinic with a plan of care."
* status = #active
* intent = #order
* category = CSReferralCategory#back-referral "Back-referral"
* code = $SCT#3457005
* code.text = "Patient referral"
* subject = Reference(PatientExample)
* encounter = Reference(TargetFacilityEncounterExample)
* occurrenceDateTime = "2026-12-03T10:00:00+05:30"
* requester = Reference(GeneralPractitionerExample)
* performer = Reference(OrganizationExample)
* note[+].text = "Continue current medication. Review in the referring clinic in 3 months."
