//
//  DiaryMealFieldsView.swift
//  NurseryConnect
//
//  Purpose: Field group for meal diary entry creation including allergy prompts.
//  Created by Thihansi Gunawardena on 2026-04-03.
//

import SwiftUI

// MARK: - DiaryMealFieldsView

/// Field group for meal diary entries including allergy prompts.
struct DiaryMealFieldsView: View {
    @Binding var draft: DiaryEntryDraft
    let validation: [String: String]
    let showValidation: Bool
    let child: Child

    // modules.meals.accent.light — peach #FFA06E
    private let accent = Color(hex: "#FFA06E")

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {

            // Allergy banner
            if !child.allergies.isEmpty {
                prettyAllergyBanner
                if draft.ncMealConflictDetected(allergies: child.allergies) {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(Color(hex: "#FF8880"))
                            .font(.caption.weight(.bold))
                        Text("Check foods and notes against recorded allergens below.")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color(hex: "#FF8880"))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color(hex: "#FF8880").opacity(0.09), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color(hex: "#FF8880").opacity(0.30), lineWidth: 1)
                    )
                }
            }

            // Drink only toggle
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Drink only")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color(hex: "#252A5A"))
                    Text("Hide meal slot and foods — log fluids only.")
                        .font(.caption)
                        .foregroundStyle(Color(hex: "#6B74A8"))
                }
                Spacer()
                Toggle("", isOn: $draft.mealDrinkOnly)
                    .tint(accent)
                    .labelsHidden()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)

            if !draft.mealDrinkOnly {
                lightPickerField(label: "Meal Slot", isRequired: true, errorKey: "mealSlot") {
                    Picker("Meal slot", selection: bindingMealSlot) {
                        ForEach(MealSlot.allCases, id: \.self) { slot in
                            Text(slot.displayTitle).tag(Optional(slot))
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(accent)
                }

                foodItemsSection

                lightPickerField(label: "Amount Eaten", isRequired: true, errorKey: "mealConsumption") {
                    Picker("Amount eaten", selection: bindingMealConsumption) {
                        ForEach(MealConsumption.allCases, id: \.self) { item in
                            Text(item.displayTitle).tag(Optional(item))
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(accent)
                }
            }

            // Fluid intake stepper
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    if draft.mealDrinkOnly {
                        DiaryFieldChrome.requiredLabel("Fluid Intake (ml)")
                    } else {
                        Text("Fluid Intake (ml)")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color(hex: "#252A5A"))
                        DiaryFieldChrome.optionalCaption()
                    }
                }
                HStack(spacing: 10) {
                    Image(systemName: "drop.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color(hex: "#6DD0FF"))
                    Stepper(value: $draft.fluidIntakeMl, in: 0...1000, step: 10) {
                        Text("\(draft.fluidIntakeMl) ml")
                            .font(.body.weight(.bold))
                            .foregroundStyle(Color(hex: "#252A5A"))
                    }
                    .tint(accent)
                }
                DiaryFieldChrome.InlineError(
                    message: validation["fluid"],
                    show: showValidation && validation["fluid"] != nil
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)

            // Drink type
            lightPickerField(
                label: draft.fluidIntakeMl > 0 ? "Drink Type" : "Drink Type",
                isRequired: draft.fluidIntakeMl > 0,
                errorKey: "drinkType"
            ) {
                Picker("Drink type", selection: bindingDrinkType) {
                    ForEach(DrinkType.allCases, id: \.self) { drink in
                        Text(drink.displayTitle).tag(Optional(drink))
                    }
                }
                .pickerStyle(.menu)
                .tint(accent)
            }
            if draft.drinkType == .other {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        DiaryFieldChrome.requiredLabel("Specify Drink")
                        Spacer(minLength: 0)
                        TextField("e.g. Coconut water", text: $draft.customDrinkType)
                            .multilineTextAlignment(.trailing)
                            .foregroundStyle(Color(hex: "#252A5A"))
                            .tint(accent)
                            .frame(maxWidth: 170)
                    }
                    DiaryFieldChrome.InlineError(
                        message: validation["drinkTypeOther"],
                        show: showValidation && validation["drinkTypeOther"] != nil
                    )
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
                )
                .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)
            }

            // Meal notes
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Meal Notes")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(hex: "#252A5A"))
                    DiaryFieldChrome.optionalCaption()
                }
                ZStack(alignment: .topLeading) {
                    if draft.details.isEmpty {
                        Text("Foods offered and response…")
                            .foregroundStyle(Color(hex: "#9BA3C8"))
                            .font(.body)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $draft.details)
                        .scrollContentBackground(.hidden)
                        .foregroundStyle(Color(hex: "#252A5A"))
                        .tint(accent)
                        .frame(minHeight: 90)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                }
                .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
                )
                .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)
            }
        }
    }

    // MARK: - Foods Section

    private var foodItemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    DiaryFieldChrome.requiredLabel("Foods Eaten")
                    Spacer(minLength: 0)
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            draft.mealFoodItems.append("")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(accent)
                    }
                    .accessibilityLabel("Add food item")
                }

                if draft.mealFoodItems.isEmpty {
                    Text("Tap + to add foods the child ate.")
                        .font(.caption)
                        .foregroundStyle(Color(hex: "#9BA3C8"))
                        .padding(.vertical, 4)
                }

                ForEach(Array(draft.mealFoodItems.enumerated()), id: \.offset) { index, _ in
                    HStack(spacing: 10) {
                        TextField("e.g. rice, carrots", text: bindingForFood(at: index))
                            .foregroundStyle(Color(hex: "#252A5A"))
                            .tint(accent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(Color.white.opacity(0.95), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color(hex: "#D7DBF0"), lineWidth: 1)
                            )

                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                var foods: [String] = draft.mealFoodItems
                                foods.remove(at: index)
                                draft.mealFoodItems = foods
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(Color(hex: "#C8CCE8"))
                        }
                        .accessibilityLabel("Remove food item")
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)

            DiaryFieldChrome.InlineError(
                message: validation["mealFoodItems"],
                show: showValidation && validation["mealFoodItems"] != nil
            )
        }
    }

    // MARK: - Light Picker Field

    @ViewBuilder
    private func lightPickerField<Content: View>(
        label: String,
        isRequired: Bool,
        errorKey: String,
        @ViewBuilder picker: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                if isRequired {
                    DiaryFieldChrome.requiredLabel(label)
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(label)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color(hex: "#252A5A"))
                        DiaryFieldChrome.optionalCaption()
                    }
                }
                Spacer(minLength: 0)
                picker()
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .lineLimit(1)
                    .minimumScaleFactor(0.9)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color(hex: "#C8CCE8"), lineWidth: 1)
            )
            .shadow(color: Color(hex: "#A898FF").opacity(0.07), radius: 4, x: 0, y: 2)

            DiaryFieldChrome.InlineError(
                message: validation[errorKey],
                show: showValidation && validation[errorKey] != nil
            )
        }
    }

    private var prettyAllergyBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: "exclamationmark.shield.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.white)
                Text("Allergy Alert")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.white)
                Spacer(minLength: 0)
            }
            Text(child.allergies.joined(separator: ", "))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.white.opacity(0.96))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            LinearGradient(
                colors: [Color.alertRed.opacity(0.86), Color.alertRed.opacity(0.66)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.35), lineWidth: 1)
                .allowsHitTesting(false)
        )
        .shadow(color: Color.alertRed.opacity(0.25), radius: 10, x: 0, y: 5)
    }

    // MARK: - Helpers

    private func bindingForFood(at index: Int) -> Binding<String> {
        Binding(
            get: {
                guard draft.mealFoodItems.indices.contains(index) else { return "" }
                return draft.mealFoodItems[index]
            },
            set: { newValue in
                guard draft.mealFoodItems.indices.contains(index) else { return }
                draft.mealFoodItems[index] = newValue
            }
        )
    }

    private var bindingMealSlot: Binding<MealSlot?> {
        Binding(get: { draft.mealSlot }, set: { draft.mealSlot = $0 })
    }

    private var bindingMealConsumption: Binding<MealConsumption?> {
        Binding(get: { draft.mealConsumption }, set: { draft.mealConsumption = $0 })
    }

    private var bindingDrinkType: Binding<DrinkType?> {
        Binding(
            get: { draft.drinkType },
            set: { newValue in
                draft.drinkType = newValue
                if newValue != .other {
                    draft.customDrinkType = ""
                }
            }
        )
    }
}
