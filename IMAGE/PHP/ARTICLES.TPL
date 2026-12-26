{* ARTICLES.TPL - gabarit Smarty : PHP Developer le colore et l'edite ;
   le Serveur Web d'OS2-Zero n'a pas de moteur Smarty (il ne l'execute pas) *}
{extends file="base.tpl"}
{block name="contenu"}
  <h1>{$titre|escape:'html'}</h1>
  {if $articles}
    <ul>
    {foreach $articles as $a}
      <li class="{cycle values='pair,impair'}">
        <a href="{$a.url}">{$a.titre|upper}</a> ({$a.date|date_format:"%d/%m/%Y"})
      </li>
    {foreachelse}
      <li>Aucun article.</li>
    {/foreach}
    </ul>
  {/if}
  {assign var="total" value=$articles|@count}
  <p>{$total} article(s).</p>
  <script>
    function bonjour() { alert('Bonjour !'); }
  </script>
  {include file="pied.tpl" annee=2026}
{/block}
