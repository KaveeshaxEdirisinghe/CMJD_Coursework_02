package com.gearrentpro.ui;

import com.gearrentpro.controller.ReturnController;
import com.gearrentpro.entity.UserSession;
import com.gearrentpro.service.ReturnService;
import javafx.geometry.Insets;
import javafx.scene.control.*;
import javafx.scene.layout.GridPane;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;

import java.math.BigDecimal;
import java.time.LocalDate;

public class ReturnView extends VBox {
    private final ReturnController controller = new ReturnController();

    public ReturnView(Stage stage, UserSession session) {
        setPadding(new Insets(18));
        setSpacing(10);

        Label h = new Label("Return & Settlement");
        h.setStyle("-fx-font-size: 16px; -fx-font-weight: bold;");

        GridPane g = new GridPane();
        g.setHgap(10); g.setVgap(10);

        TextField rentalId = new TextField(); rentalId.setPromptText("e.g. 1");
        DatePicker actual = new DatePicker(LocalDate.now());
        TextField damageCharge = new TextField(); damageCharge.setPromptText("0.00");
        TextField damageDesc = new TextField(); damageDesc.setPromptText("optional");

        TextArea out = new TextArea();
        out.setEditable(false);
        out.setPrefRowCount(8);

        Button process = new Button("Process Return");
        Button back = new Button("Back");

        process.setOnAction(e -> {
            try {
                BigDecimal dc = new BigDecimal(damageCharge.getText().trim());
                ReturnService.Settlement s = controller.processReturn(
                        Integer.parseInt(rentalId.getText().trim()),
                        actual.getValue(),
                        damageDesc.getText().trim().isEmpty() ? null : damageDesc.getText().trim(),
                        dc
                );

                out.setText("""
                        Late days: %d
                        Late fee: %s
                        Total charges: %s
                        Refund: %s
                        Additional pay: %s
                        """.formatted(s.lateDays(), s.lateFee(), s.totalCharges(), s.refund(), s.additionalPay()));
            } catch (Exception ex) {
                out.setText("ERROR: " + ex.getMessage());
            }
        });

        back.setOnAction(e -> stage.getScene().setRoot(new MainMenuView(stage, session)));

        g.addRow(0, new Label("Rental ID"), rentalId);
        g.addRow(1, new Label("Actual Return Date"), actual);
        g.addRow(2, new Label("Damage Description"), damageDesc);
        g.addRow(3, new Label("Damage Charge"), damageCharge);

        getChildren().addAll(h, g, process, out, back);
    }
}

