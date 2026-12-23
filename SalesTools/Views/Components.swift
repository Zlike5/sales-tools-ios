import SwiftUI

struct ToolCard<Content: View>: View {
    let title: String
    let subtitle: String?
    let trailing: AnyView?
    @ViewBuilder let content: () -> Content

    init(
        title: String,
        subtitle: String? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = nil
        self.content = content
    }

    init<Trailing: View>(
        title: String,
        subtitle: String? = nil,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = AnyView(trailing())
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 12) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.navy)
                    Spacer(minLength: 0)
                    if let trailing {
                        trailing
                    }
                }
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Divider()
                    .background(AppTheme.clearBackground)
                    .padding(.top, 2)
            }

            content()
        }
        .padding(16)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

struct ResultsBox<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 10) {
            content()
        }
        .padding(14)
        .background(AppTheme.resultBackground)
        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }
}

struct ResultRow: View {
    let label: String
    let value: String
    var valueColor: Color = AppTheme.textPrimary
    var isEmphasized: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(isEmphasized ? .subheadline.weight(.bold) : .subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
            Spacer()
            Text(value)
                .font(isEmphasized ? .headline.weight(.bold) : .subheadline.weight(.bold))
                .foregroundStyle(valueColor)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
        }
    }
}

struct ClearButton: View {
    let title: String
    let action: () -> Void

    init(_ title: String = "Clear", action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(AppTheme.clearBackground)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(AppTheme.inputBorder, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct NumericInputField: View {
    let label: String
    var hint: String? = nil
    var placeholder: String = "0"
    @Binding var text: String
    var isDisabled: Bool = false
    var keyboardType: UIKeyboardType = .decimalPad

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.weight(.bold))
                .foregroundStyle(isDisabled ? AppTheme.textSecondary.opacity(0.65) : AppTheme.textPrimary)
                .lineLimit(2)

            if let hint {
                Text(hint)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.hint)
                    .fixedSize(horizontal: false, vertical: true)
            }

            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .disabled(isDisabled)
                .font(.subheadline)
                .foregroundStyle(isDisabled ? AppTheme.textSecondary : AppTheme.textPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 9)
                .background(isDisabled ? AppTheme.clearBackground : Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(AppTheme.inputBorder, lineWidth: 1)
                )
        }
    }
}

struct CompactNumericField: View {
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .decimalPad

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(keyboardType)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .font(.subheadline)
            .foregroundStyle(AppTheme.textPrimary)
            .padding(.horizontal, 8)
            .padding(.vertical, 7)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(AppTheme.inputBorder, lineWidth: 1)
            )
    }
}

extension View {
    func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }

    func numberPadToolbar() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    dismissKeyboard()
                }
                .fontWeight(.semibold)
                .foregroundStyle(AppTheme.primary)
            }
        }
    }
}
