### Status of this page

This page is a **proposal** for review by the Interoperability Group. It is not yet approved.

### Scope

This page tells how systems exchange three types of patient movement through the Digital Health Platform (DHP):

| Category (CSReferralCategory) | Meaning | ServiceRequest profile | Task profile |
|---|---|---|---|
| `inpatient-transfer` | An admitted patient goes to another hospital for continued inpatient care. | [TransferServiceRequest](StructureDefinition-transfer-request.html) | [TransferTask](StructureDefinition-transfer-task.html) |
| `return-transfer` | A transferred patient goes back to the original hospital. | [TransferServiceRequest](StructureDefinition-transfer-request.html) | [TransferTask](StructureDefinition-transfer-task.html) |
| `referral` | A patient is referred to another institution or clinic (for example a specialist clinic). | [GeneralReferralServiceRequest](StructureDefinition-general-referral-request.html) | [ReferralTask](StructureDefinition-referral-task.html) |
| `back-referral` | A clinic sends the patient back to the referring clinic or institution with a plan of care. | [GeneralReferralServiceRequest](StructureDefinition-general-referral-request.html) | [ReferralTask](StructureDefinition-referral-task.html) |

### Roles

- **Sending hospital**: the HIS of the hospital where the patient is now.
- **Receiving hospital**: the HIS of the hospital that receives the patient.
- **DHP**: the FHIR server of the Digital Health Platform. Hospitals do not send to each other directly. Each hospital sends to the DHP and reads from the DHP.

### Inpatient transfer: step by step

| Step | Who | What the system does | Task.status |
|---|---|---|---|
| 1 | Sending | The doctor decides to transfer. The HIS creates a **TransferServiceRequest**: `category` = `inpatient-transfer`, `priority`, `performer` = receiving hospital, `performerType` = specialty, `reasonCode` = diagnosis, `supportingInfo` = clinical summary. | |
| 2 | Sending | The HIS creates a **TransferTask**: `focus` = the request, `owner` = receiving hospital. It sends both to the DHP in one transaction Bundle. | `requested` |
| 3 | Receiving | The HIS finds new tasks where `owner` = its own HIN (by a search or a Subscription). | `received` |
| 4a | Receiving | The hospital accepts. `businessStatus` can show, for example, "bed allocated". | `accepted` |
| 4b | Receiving | The hospital rejects. `statusReason` gives the reason from VSTransferRejectionReason. The sending hospital can then send a new request to another hospital. | `rejected` |
| 5 | Sending | The patient leaves. The HIS closes the inpatient Encounter: `hospitalization.dischargeDisposition` = `other-hcf`, `hospitalization.destination` = receiving hospital. It sends the patient summary (IPS document). | `in-progress` |
| 6 | Receiving | The patient arrives. The HIS opens a new Encounter: `basedOn` = the TransferServiceRequest, `hospitalization.origin` = sending hospital, `hospitalization.admitSource` = `hosp-trans`. | |
| 7 | Receiving | The HIS completes the task. `output` points to the new Encounter. | `completed` |

If the sending hospital cancels the transfer, it sets `Task.status` = `cancelled` and `ServiceRequest.status` = `revoked`.

For a **return transfer**, the same steps apply in the other direction, with `category` = `return-transfer`.

### Referral and back-referral

The same pattern applies with GeneralReferralServiceRequest and ReferralTask:

- The referring institution sets `category` = `referral`, `performer` = the receiving institution and `performerType` = the clinic or specialty.
- The receiving institution updates the ReferralTask (`received`, `accepted` or `rejected`, `completed`).
- At the end of care, the receiving clinic creates a new GeneralReferralServiceRequest with `category` = `back-referral`. The `performer` is the original referring institution. The plan of care goes in `note` or `supportingInfo`.

Steps 5 and 6 (closing and opening an inpatient Encounter) do not apply to a referral.

### Examples

- [TransferServiceRequestExample](ServiceRequest-TransferServiceRequestExample.html)
- [TransferTaskExample](Task-TransferTaskExample.html) (accepted)
- [TransferTaskCompletedExample](Task-TransferTaskCompletedExample.html) (completed)
- [SendingInpatientEncounterExample](Encounter-SendingInpatientEncounterExample.html)
- [ReceivingInpatientEncounterExample](Encounter-ReceivingInpatientEncounterExample.html)
- [BackReferralServiceRequestExample](ServiceRequest-BackReferralServiceRequestExample.html)

### Open points for the Interoperability Group

1. Agree the codes in CSReferralCategory, CSTransferReason and CSTransferRejectionReason.
2. Agree the SNOMED CT code for the transfer (`19712007` "Patient transfer, to another health care facility").
3. Decide how the receiving HIS finds new tasks: a search at a fixed interval, or a FHIR Subscription on the DHP.
4. Decide whether `performerType` uses SNOMED CT specialties or a national specialty list.
