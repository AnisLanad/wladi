"use client";

import { zodResolver } from "@hookform/resolvers/zod";
import { useTranslations } from "next-intl";
import { useId } from "react";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";

import { FormField } from "@/components/shared/form-field";
import { Input } from "@/components/ui/input";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { FormSwitch, ReferenceDialog } from "@/features/catalog/components/reference-kit";
import { fromLocalInput, toLocalInput } from "@/features/catalog/datetime";
import { applyApiErrors, errorMessage } from "@/lib/forms";
import { useFieldErrorMessage } from "@/lib/i18n";

import { useSaveCoupon } from "../hooks";
import { couponSchema, toAmount, type CouponValues } from "../schemas";
import { COUPON_TYPES, type AdminCoupon, type CouponWrite } from "../types";

const orNull = (value: string) => (value.trim() === "" ? null : toAmount(value));
const countOrNull = (value: string) => (value.trim() === "" ? null : Number(value));

export function toCouponWrite(values: CouponValues): CouponWrite {
  return {
    code: values.code.trim().toUpperCase(),
    name: values.name.trim(),
    description: values.description.trim(),
    type: values.type,
    value: values.type === "free_shipping" ? "0" : toAmount(values.value || "0"),
    max_discount: values.type === "percent" ? orNull(values.max_discount) : null,
    min_order_amount: orNull(values.min_order_amount),
    max_uses: countOrNull(values.max_uses),
    max_uses_per_user: countOrNull(values.max_uses_per_user),
    starts_at: fromLocalInput(values.starts_at),
    ends_at: fromLocalInput(values.ends_at),
    is_active: values.is_active,
    is_public: values.is_public,
  };
}

/** Création / modification d'un code promo (pas de maquette). */
export function CouponDialog({ coupon, onClose }: { coupon?: AdminCoupon; onClose: () => void }) {
  const t = useTranslations("promotions.coupons");
  const tc = useTranslations("common");
  const formId = useId();
  const save = useSaveCoupon();
  const translate = useFieldErrorMessage();
  const form = useForm<CouponValues>({
    resolver: zodResolver(couponSchema),
    defaultValues: {
      code: coupon?.code ?? "",
      name: coupon?.name ?? "",
      description: coupon?.description ?? "",
      type: coupon?.type ?? "percent",
      value: coupon && coupon.type !== "free_shipping" ? coupon.value : "",
      max_discount: coupon?.max_discount ?? "",
      min_order_amount: coupon?.min_order_amount ?? "",
      max_uses: coupon?.max_uses != null ? String(coupon.max_uses) : "",
      max_uses_per_user:
        coupon === undefined
          ? "1"
          : coupon.max_uses_per_user != null
            ? String(coupon.max_uses_per_user)
            : "",
      starts_at: toLocalInput(coupon?.starts_at),
      ends_at: toLocalInput(coupon?.ends_at),
      is_active: coupon?.is_active ?? true,
      is_public: coupon?.is_public ?? false,
    },
  });
  const { errors } = form.formState;
  const type = form.watch("type");

  const onSubmit = form.handleSubmit(async (values) => {
    try {
      await save.mutateAsync({ id: coupon?.id, values: toCouponWrite(values) });
      toast.success(t("saved"));
      onClose();
    } catch (error) {
      if (!applyApiErrors(error, form.setError)) toast.error(errorMessage(error, tc("saveError")));
    }
  });

  return (
    <ReferenceDialog
      open
      onOpenChange={(open) => !open && onClose()}
      title={coupon ? t("editTitle") : t("createTitle")}
      description={t("dialogDescription")}
      formId={formId}
      pending={save.isPending}
    >
      <form
        id={formId}
        noValidate
        onSubmit={onSubmit}
        className="grid max-h-[65vh] grid-cols-2 gap-4 overflow-y-auto pr-1"
      >
        <FormField
          id="coupon-code"
          label={t("fields.code")}
          hint={t("hints.code")}
          error={translate(errors.code?.message)}
          required
        >
          <Input
            id="coupon-code"
            className="uppercase"
            autoComplete="off"
            aria-invalid={Boolean(errors.code)}
            {...form.register("code")}
          />
        </FormField>
        <FormField
          id="coupon-name"
          label={t("fields.name")}
          hint={t("hints.name")}
          error={translate(errors.name?.message)}
          required
        >
          <Input id="coupon-name" aria-invalid={Boolean(errors.name)} {...form.register("name")} />
        </FormField>
        <FormField
          id="coupon-description"
          label={t("fields.description")}
          error={translate(errors.description?.message)}
          className="col-span-2"
        >
          <Textarea
            id="coupon-description"
            rows={2}
            aria-invalid={Boolean(errors.description)}
            {...form.register("description")}
          />
        </FormField>
        <FormField id="coupon-type" label={t("fields.type")} required>
          <Controller
            control={form.control}
            name="type"
            render={({ field }) => (
              <Select value={field.value} onValueChange={field.onChange}>
                <SelectTrigger id="coupon-type" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {COUPON_TYPES.map((value) => (
                    <SelectItem key={value} value={value}>
                      {t(`types.${value}`)}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            )}
          />
        </FormField>
        {type === "free_shipping" ? (
          <p className="self-end pb-2 text-label text-secondary">{t("hints.freeShipping")}</p>
        ) : (
          <FormField
            id="coupon-value"
            label={type === "percent" ? t("fields.percent") : t("fields.amount")}
            error={translate(errors.value?.message)}
            required
          >
            <Input
              id="coupon-value"
              inputMode="decimal"
              aria-invalid={Boolean(errors.value)}
              {...form.register("value")}
            />
          </FormField>
        )}
        {type === "percent" && (
          <FormField
            id="coupon-max-discount"
            label={t("fields.maxDiscount")}
            hint={t("hints.optional")}
            error={translate(errors.max_discount?.message)}
          >
            <Input
              id="coupon-max-discount"
              inputMode="decimal"
              aria-invalid={Boolean(errors.max_discount)}
              {...form.register("max_discount")}
            />
          </FormField>
        )}
        <FormField
          id="coupon-min-order"
          label={t("fields.minOrder")}
          hint={t("hints.optional")}
          error={translate(errors.min_order_amount?.message)}
        >
          <Input
            id="coupon-min-order"
            inputMode="decimal"
            aria-invalid={Boolean(errors.min_order_amount)}
            {...form.register("min_order_amount")}
          />
        </FormField>
        <FormField
          id="coupon-max-uses"
          label={t("fields.maxUses")}
          hint={t("hints.unlimited")}
          error={translate(errors.max_uses?.message)}
        >
          <Input
            id="coupon-max-uses"
            inputMode="numeric"
            aria-invalid={Boolean(errors.max_uses)}
            {...form.register("max_uses")}
          />
        </FormField>
        <FormField
          id="coupon-max-per-user"
          label={t("fields.maxUsesPerUser")}
          hint={t("hints.unlimited")}
          error={translate(errors.max_uses_per_user?.message)}
        >
          <Input
            id="coupon-max-per-user"
            inputMode="numeric"
            aria-invalid={Boolean(errors.max_uses_per_user)}
            {...form.register("max_uses_per_user")}
          />
        </FormField>
        <FormField
          id="coupon-starts"
          label={t("fields.startsAt")}
          hint={t("hints.optional")}
          error={translate(errors.starts_at?.message)}
        >
          <Input id="coupon-starts" type="datetime-local" {...form.register("starts_at")} />
        </FormField>
        <FormField
          id="coupon-ends"
          label={t("fields.endsAt")}
          hint={t("hints.optional")}
          error={translate(errors.ends_at?.message)}
        >
          <Input id="coupon-ends" type="datetime-local" {...form.register("ends_at")} />
        </FormField>
        <FormSwitch
          control={form.control}
          name="is_active"
          id="coupon-active"
          label={t("fields.active")}
        />
        <FormSwitch
          control={form.control}
          name="is_public"
          id="coupon-public"
          label={t("fields.public")}
        />
      </form>
    </ReferenceDialog>
  );
}
