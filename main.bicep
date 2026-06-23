// ============================================================
// main.bicep — Deny Public IP Creation Policy
// ============================================================

targetScope = 'subscription'

// ---------------------------------------------------------------
// Parameters — all values supplied via parameters.json
// ---------------------------------------------------------------

@description('Display name shown in the Azure Portal for this policy.')
param policyDisplayName string

@description('Description of what this policy enforces.')
param policyDescription string

@description('The category under which this policy appears in the Azure Portal.')
param policyCategory string

@description('The enforcement effect for the policy assignment.')
@allowed([
  'Deny'
  'Audit'
  'Disabled'
])
param policyEffect string

@description('The policy type. Should be Custom for user-defined policies.')
param policyType string

@description('Policy mode. All evaluates all resource types.')
param policyMode string

@description('Version of the policy definition.')
param policyVersion string

@description('Enforcement mode for the policy assignment.')
param enforcementMode string

@description('Metadata field capturing who assigned this policy.')
param assignedBy string

@description('Optional list of scopes excluded from this policy assignment.')
param excludedScopes array

// ---------------------------------------------------------------
// Variables
// ---------------------------------------------------------------

var policyDefinitionName = 'policy-${toLower(replace(policyDisplayName, ' ', '-'))}'
var policyAssignmentName  = 'assign-${toLower(replace(policyDisplayName, ' ', '-'))}'

// Load policy rule and policy parameters from external JSON files
var policyRule           = loadJsonContent('policy-rule.json')
var policyParameters     = loadJsonContent('policy-parameters.json')

// ---------------------------------------------------------------
// Policy Definition
// ---------------------------------------------------------------

resource policyDefinition 'Microsoft.Authorization/policyDefinitions@2021-06-01' = {
  name: policyDefinitionName
  properties: {
    displayName: policyDisplayName
    description: policyDescription
    policyType:  policyType
    mode:        policyMode
    metadata: {
      category: policyCategory
      version:  policyVersion
    }
    parameters: policyParameters
    policyRule: policyRule
  }
}

// ---------------------------------------------------------------
// Policy Assignment
// ---------------------------------------------------------------

resource policyAssignment 'Microsoft.Authorization/policyAssignments@2022-06-01' = {
  name: policyAssignmentName
  properties: {
    displayName:        policyDisplayName
    description:        policyDescription
    policyDefinitionId: policyDefinition.id
    enforcementMode:    enforcementMode
    notScopes:          excludedScopes
    parameters: {
      effect: {
        value: policyEffect
      }
    }
    metadata: {
      assignedBy: assignedBy
    }
  }
}

// ---------------------------------------------------------------
// Outputs
// ---------------------------------------------------------------

@description('Resource ID of the created policy definition.')
output policyDefinitionId string = policyDefinition.id

@description('Resource ID of the created policy assignment.')
output policyAssignmentId string = policyAssignment.id

@description('Name of the policy definition resource.')
output policyDefinitionName string = policyDefinition.name

@description('Name of the policy assignment resource.')
output policyAssignmentName string = policyAssignment.name
