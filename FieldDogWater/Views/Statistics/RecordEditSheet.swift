//
//  RecordEditSheet.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct RecordEditSheet: View {
    public let record: WaterRecord
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var amountText: String = ""
    @State private var selectedDrinkID: String = "water"
    @State private var recordDate: Date = Date()
    @State private var note: String = ""
    
    public init(record: WaterRecord, viewModel: HydrationViewModel) {
        self.record = record
        self.viewModel = viewModel
        let displayAmount = viewModel.volumeUnit.fromML(record.amountML)
        _amountText = State(initialValue: String(format: "%.0f", displayAmount.rounded()))
        _selectedDrinkID = State(initialValue: record.drinkTypeID ?? "water")
        _recordDate = State(initialValue: record.timestamp)
        _note = State(initialValue: record.note ?? "")
    }
    
    public var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(LocalizedStringKey("record_amount_label"))) {
                    HStack {
                        TextField(viewModel.volumeUnit.symbol, text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.title3.weight(.bold))
                        Text(viewModel.volumeUnit.symbol)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Section(header: Text(LocalizedStringKey("record_drink_type"))) {
                    Picker(LocalizedStringKey("record_drink_type"), selection: $selectedDrinkID) {
                        if !viewModel.customDrinks.isEmpty {
                            Section(header: Text(LocalizedStringKey("drink_category_custom"))) {
                                ForEach(viewModel.customDrinks) { custom in
                                    HStack {
                                        Image(systemName: custom.icon)
                                        Text(custom.name)
                                    }
                                    .tag(custom.id)
                                }
                            }
                        }
                        Section {
                            ForEach(DrinkCatalog.allDrinks) { drink in
                                HStack {
                                    Image(systemName: drink.icon)
                                    Text(drink.displayName)
                                }
                                .tag(drink.id)
                            }
                        }
                    }
                }
                
                Section(header: Text(LocalizedStringKey("record_time_label"))) {
                    DatePicker(LocalizedStringKey("record_time_label"), selection: $recordDate, displayedComponents: [.date, .hourAndMinute])
                    TextField(LocalizedStringKey("record_note_placeholder"), text: $note)
                }
                
                Section {
                    Button(role: .destructive) {
                        AppHaptics.tap()
                        viewModel.deleteRecord(record)
                        dismiss()
                    } label: {
                        HStack {
                            Spacer()
                            Text(LocalizedStringKey("record_delete_button"))
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle(LocalizedStringKey("record_edit_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(LocalizedStringKey("btn_save")) {
                        if let enteredAmount = Double(amountText), enteredAmount > 0 {
                            AppHaptics.tap()
                            let storageML = viewModel.volumeUnit.toML(enteredAmount)
                            viewModel.updateRecord(
                                record: record,
                                newAmount: storageML,
                                newTimestamp: recordDate,
                                newDrinkTypeID: selectedDrinkID,
                                newNote: note.isEmpty ? nil : note
                            )
                        }
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.waterBlue)
                }
            }
        }
    }
}
