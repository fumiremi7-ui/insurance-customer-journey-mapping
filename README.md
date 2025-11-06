# Insurance Customer Journey Mapping

Designed for insurance customer experience consultants, this Clarity contract maps customer journeys from awareness through claims and renewal. The platform links touchpoint analysis, pain point documentation, improvement proposals, and implementation tracking to create comprehensive experience optimization workflows.

## Core Components

Journeys define insurance product experiences by customer segment with phase boundaries. Touchpoints capture interaction details across channels with satisfaction scoring. Pain points connect to specific touchpoints with severity and frequency classifications. Improvement designs propose solutions with effort estimates and priority rankings. Implementations track status changes from initiation through completion with actual impact measurement.

## Design Patterns

The create-journey function increments a global counter for analytics. All score fields validate against 0-100 ranges for consistency. Complete-implementation requires the implementing user to finalize their own work, preventing unauthorized completions. The function uses merge to update only status, completion date, and actual impact while preserving other implementation details. Timestamps throughout use stacks-block-height for blockchain-native time tracking.
