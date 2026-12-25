defmodule OperatorHost.PersonaIllustrations do
  @moduledoc false
  use Phoenix.Component

  def dispatcher(assigns) do
    ~H"""
    <svg viewBox="0 0 100 100" aria-hidden="true" focusable="false">
      <circle cx="50" cy="50" r="49" fill="#d9e7f3" />
      <path fill="#b8cfe2" d="M6 58h16V43h10v23H6zm66-30h12v24h7v13H72z"/>
      <path fill="#214665" d="M14 83Q17 72 40 68h21q23 4 25 15a49 49 0 0 1-72 0Z"/>
      <path fill="#17334e" d="M22 90l6-15 12-5 10 29Q33 99 22 90Zm42 7 10-22 5 15Z"/>
      <path fill="#f4f8f9" d="M34 70l16 24 16-24-9-6H43Z"/>
      <path fill="#c4866c" d="M41 57h18v12l-9 10-9-10Z"/>
      <path fill="#793e2b" d="M29 61Q16 58 22 46q-8-8 0-15-1-11 10-12 2-10 13-7 9-7 16 1 13-1 14 10 9 5 5 14 7 10-2 17-1 9-13 8Z"/>
      <path fill="#a85c3c" d="M23 33q2-11 13-12 10-10 18-6-9 1-12 8-11 0-19 10Zm38-15q11-1 15 14-7-9-15-14Z"/>
      <path fill="#e6a17e" d="M32 34Q43 33 51 23q3 8 17 12v11Q65 65 51 68 36 65 32 48Z"/>
      <path fill="#ffd1af" d="M35 36q10-2 16-10 3 7 14 10v11Q63 61 51 65 38 62 35 47Z"/>
      <path d="M38 39q4-3 8-1m9 0q4-2 8 1" stroke="#774332" stroke-width="2" fill="none" stroke-linecap="round"/>
      <path fill="#34576b" d="M41 42a1.6 2.2 0 1 0 3.2 0 1.6 2.2 0 1 0-3.2 0m16 0a1.6 2.2 0 1 0 3.2 0 1.6 2.2 0 1 0-3.2 0"/>
      <path d="M50 43l-2 7h4" fill="none" stroke="#cc8366" stroke-width="1.5" stroke-linejoin="round"/>
      <path fill="#fff7eb" d="M44 54q7 2 14 0-7 10-14 0Z"/>
      <path fill="none" stroke="#14283d" stroke-width="4" d="M27 44q0-26 23-26t23 26"/>
      <path fill="none" stroke="#829cb4" stroke-width="1.5" d="M28 33q5-16 22-16t22 16"/>
      <rect x="23" y="38" width="10" height="17" rx="5" fill="#19344e"/>
      <rect x="67" y="38" width="10" height="17" rx="5" fill="#19344e"/>
      <path fill="none" stroke="#19344e" stroke-width="2.5" d="M72 51q-1 9-15 10"/>
      <rect x="53" y="59" width="8" height="4" rx="2" fill="#14283d"/>
      <path d="M40 66l10 13-8 3-7-12Zm20 0L50 79l8 3 7-12Z" fill="#fff"/>
      <path d="M62 83h11v3H62z" fill="#9dcee9"/>
    </svg>
    """
  end

  def driver(assigns) do
    ~H"""
    <svg viewBox="0 0 100 100" aria-hidden="true" focusable="false">
      <circle cx="50" cy="50" r="49" fill="#e3e9dd"/>
      <path fill="#c4d5cc" d="M6 60h19V45H10zm68-21h15l7 17H74z"/>
      <path fill="#213549" d="M14 83q5-13 27-16h18q22 3 27 16a49 49 0 0 1-72 0Z"/>
      <path fill="#c48660" d="M40 56h20v14l-10 9-10-9Z"/>
      <path fill="#583c31" d="M30 26h40l-2 27H32Z"/>
      <path fill="#f1b88e" d="M32 33h36v10q8-3 5 5-1 4-6 4-5 14-17 16-12-2-17-16-5 0-6-4-3-8 5-5Z"/>
      <path fill="#f9cca1" d="M36 35h29v12Q62 61 50 64 38 61 36 47Z"/>
      <path fill="#604034" d="M34 47q3 11 10 11 6-5 12 0 7 0 10-11l-1 9q-4 11-15 13-11-2-15-13Z"/>
      <path fill="none" stroke="#54382d" stroke-width="2" stroke-linecap="round" d="M38 39l7-1m10 0 7 1M42 43v1m16-1v1"/>
      <path fill="none" stroke="#ba7651" stroke-width="1.5" d="M50 44l-2 7h4"/>
      <path fill="none" stroke="#6d3b31" stroke-width="1.5" stroke-linecap="round" d="M45 55q5 3 10 0"/>
      <path fill="#203c55" d="M29 32q0-22 21-22t21 22Z"/>
      <path fill="#365c76" d="M32 28Q34 12 49 12l-3 16Z"/>
      <path fill="none" stroke="#708ca0" stroke-width="1" d="M50 11q-6 6-6 18m6-18q6 6 6 18"/>
      <path fill="#13283a" d="M29 31q21-10 42 0l5 5q-26-5-52 0Z"/>
      <path fill="#91bdcc" d="M46 19h8v4h-8z"/>
      <path fill="#ffb439" d="M26 72l12-5 12 27 12-27 12 5 3 19q-27 16-54 0Z"/>
      <path fill="#e38b23" d="M26 72l6-3 9 29-9-3Zm48 0-6-3-9 29 9-3Z"/>
      <path fill="#e5eef0" d="M31 70l5-2 9 31-6-1Zm38 0-5-2-9 31 6-1Z"/>
      <path fill="#2b455b" d="M40 65l10 13-6 7-9-16Zm20 0L50 78l6 7 9-16Z"/>
    </svg>
    """
  end
end
