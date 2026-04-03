//
//  DiaryMealFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for meal diary entry creation including allergy prompts.
//  Author: Thihansi Gunawardena
//  Date: 2026-04-03
//

import SwiftUI

// MARK: - DiaryMealFieldsView

/// Field group for meal diary entries including allergy prompts.
struct DiaryMealFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool
    let child: Child

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !child.allergies.isEmpty {
                AllergyWarningBanner(allergies: child.allergies)
                if draft.ncMealConflictDetected(allergies: child.allergies) {
                    Text("Check this meal against recorded allergens in the description below.")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.alertRed)
                }
            }
            Picker("Meal", selection: bindingMealSlot) {
                ForEach(MealSlot.allCases, id: \.self) { slot in
                    Text(slot.displayTitle).tag(Optional(slot))
                }
            }
            if shouldShowError(key: "mealSlot") {
                validationText(for: "mealSlot")
            }
            Picker("Amount eaten", selection: bindingMealConsumption) {
                ForEach(MealConsumption.allCases, id: \.self) { item in
                    Text(item.displayTitle).tag(Optional(item))
                }
            }
            if shouldShowError(key: "mealConsumption") {
                validationText(for: "mealConsumption")
            }
            Stepper(value: $draft.fluidIntakeMl, in: 0...1000, step: 10) {
                Text("Fluid intake: \(draft.fluidIntakeMl) ml")
            }
            if shouldShowError(key: "fluid") {
                validationText(for: "fluid")
            }
            Picker("Drink", selection: bindingDrinkType) {
                ForEach(DrinkType.allCases, id: \.self) { drink in
                    Text(drink.displayTitle).tag(Optional(drink))
                }
            }
            if shouldShowError(key: "drinkType") {
                validationText(for: "drinkType")
            }
            labeledField(title: "Meal notes") {
                TextField("Foods offered and response", text: $draft.details, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3, reservesSpace: true)
            }
        }
    }

    private var bindingMealSlot: Binding<MealSlot?> {
        Binding(get: { draft.mealSlot }, set: { draft.mealSlot = $0 })
    }

    private var bindingMealConsumption: Binding<MealConsumption?> {
        Binding(get: { draft.mealConsumption }, set: { draft.mealConsumption = $0 })
    }

    private var bindingDrinkType: Binding<DrinkType?> {
        Binding(get: { draft.drinkType }, set: { draft.drinkType = $0 })
    }

    private func shouldShowError(key: String) -> Bool {
        showValidation && validation[key] != nil
    }

    private func validationText(for key: String) -> some View {
        Group {
            if let message = validation[key] {
                Text(message)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.alertRed)
            }
        }
    }

    private func labeledField(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.textPrimary)
            content()
        }
    }
}

